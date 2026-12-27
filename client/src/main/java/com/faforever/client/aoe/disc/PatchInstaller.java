package com.faforever.client.aoe.disc;

import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.time.Duration;
import java.util.ArrayList;
import java.util.HexFormat;
import java.util.List;
import java.util.Locale;
import java.util.Optional;
import java.util.function.BooleanSupplier;
import java.util.zip.ZipEntry;
import java.util.zip.ZipInputStream;

/**
 * Downloads a {@link GamePatch}'s installer, checks its SHA-256 and runs it silently into the game folder (with
 * administrator rights on Windows, in the lobby's Wine prefix elsewhere).
 */
public final class PatchInstaller {

  public interface Progress {
    void update(long bytesDone, long bytesTotal);
  }

  /**
   * The unattended switches. Inno Setup: /DIR points it at the folder we installed to. UserPatch (SetupAoC.exe, per its
   * Readme): -i installs all v1.5 fixes and features without its window; it works on the folder it is run from.
   */
  static List<String> installerArguments(GamePatch.Kind kind, String installDirWindows) {
    return switch (kind) {
      case INNO -> List.of("/SILENT", "/SUPPRESSMSGBOXES", "/NORESTART", "/SP-", "/DIR=" + installDirWindows);
      case USERPATCH -> List.of("-i");
    };
  }

  private final SystemIntegration system;
  private final HttpClient http;
  private final Path cacheDir;
  /** Rise of Rome's text language, set after UPatch HD is installed; null leaves UPatch HD's English. */
  private volatile UPatchLanguage upatchLanguage;

  public PatchInstaller(SystemIntegration system, Path cacheDir) {
    this(system, HttpClient.newBuilder().followRedirects(HttpClient.Redirect.NORMAL)
        .connectTimeout(Duration.ofSeconds(30)).build(), cacheDir);
  }

  PatchInstaller(SystemIntegration system, HttpClient http, Path cacheDir) {
    this.system = system;
    this.http = http;
    this.cacheDir = cacheDir;
  }

  /** The language to switch Rise of Rome to after UPatch HD is installed (null: UPatch HD's English). */
  public PatchInstaller withUPatchLanguage(UPatchLanguage language) {
    this.upatchLanguage = language;
    return this;
  }

  /**
   * The patch's installer: from the cache if a verified copy is there, else downloaded from the first URL that
   * serves it with the right SHA-256.
   *
   * @throws IOException naming each URL's failure when none worked (e.g. an expired mirror link)
   */
  public Path download(GamePatch patch, Progress progress, BooleanSupplier cancelled)
      throws IOException, InterruptedException {
    Files.createDirectories(cacheDir);
    for (Path cached : cachedCopies(patch)) {
      if (Files.isRegularFile(cached) && matches(patch, cached)) {
        return cached;
      }
    }
    List<String> failures = new ArrayList<>();
    for (String url : patch.urls()) {
      Path part = cacheDir.resolve(patch.fileName() + ".download");
      try {
        HttpRequest request = HttpRequest.newBuilder(URI.create(url)).timeout(Duration.ofMinutes(30))
            .header("User-Agent", "AoE-Forever-client").GET().build();
        HttpResponse<InputStream> response = http.send(request, HttpResponse.BodyHandlers.ofInputStream());
        if (response.statusCode() != 200) {
          response.body().close();
          failures.add(host(url) + ": HTTP " + response.statusCode());
          continue;
        }
        long total = response.headers().firstValueAsLong("Content-Length").orElse(-1);
        try (InputStream in = response.body(); OutputStream out = Files.newOutputStream(part)) {
          byte[] buffer = new byte[1 << 16];
          long done = 0;
          int read;
          while ((read = in.read(buffer)) > 0) {
            if (cancelled.getAsBoolean()) {
              throw new InterruptedException("Download cancelled");
            }
            out.write(buffer, 0, read);
            done += read;
            progress.update(done, total);
          }
        }
        Optional<Path> used = useFile(patch, part);
        if (used.isPresent()) {
          return used.get();
        }
        failures.add(host(url) + ": not " + patch.name() + " (checksum differs)");
      } catch (IOException | IllegalArgumentException e) {
        failures.add(host(url) + ": " + e.getMessage());
      } finally {
        Files.deleteIfExists(part);
      }
    }
    throw new IOException("Could not download " + patch.name() + " (" + String.join("; ", failures) + ")");
  }

  /**
   * A file the user downloaded themselves: the release file, the installer, or a .zip holding it. Returns the copy in
   * the cache, or throws if it is not this patch.
   */
  public Path fromFile(GamePatch patch, Path chosen) throws IOException {
    Files.createDirectories(cacheDir);
    return useFile(patch, chosen).orElseThrow(() -> new IOException(chosen.getFileName() + " is not " + patch.name()
        + " (" + patch.fileName() + ")"));
  }

  private List<Path> cachedCopies(GamePatch patch) {
    List<Path> copies = new ArrayList<>(List.of(cacheDir.resolve(patch.fileName())));
    if (patch.runEntry() != null) {
      copies.add(cacheDir.resolve(patch.runEntry()));
    }
    return copies;
  }

  /** The release file itself, or the installer it holds. */
  private static boolean matches(GamePatch patch, Path file) throws IOException {
    String digest = sha256(file);
    return digest.equals(patch.sha256()) || digest.equals(patch.runSha256());
  }

  /**
   * Keeps {@code file} in the cache if it is the release file or its installer; or, if it is some other zip (e.g. a
   * mirror's), the matching .exe inside it. Empty if it holds neither.
   */
  Optional<Path> useFile(GamePatch patch, Path file) throws IOException {
    String digest = sha256(file);
    if (digest.equals(patch.sha256())) {
      return Optional.of(copyInto(file, cacheDir.resolve(patch.fileName())));
    }
    if (digest.equals(patch.runSha256())) {
      return Optional.of(copyInto(file, cacheDir.resolve(patch.runEntry())));
    }
    if (!isZip(file)) {
      return Optional.empty();
    }
    try (ZipInputStream zip = new ZipInputStream(Files.newInputStream(file))) {
      ZipEntry entry;
      while ((entry = zip.getNextEntry()) != null) {
        if (entry.isDirectory() || entry.getName().startsWith("__MACOSX/")
            || !entry.getName().toLowerCase(Locale.ROOT).endsWith(".exe")) {
          continue;
        }
        Path candidate = Files.createTempFile(cacheDir, "patch", ".exe");
        try {
          Files.copy(zip, candidate, StandardCopyOption.REPLACE_EXISTING);
          String entryDigest = sha256(candidate);
          if (entryDigest.equals(patch.sha256())) {
            return Optional.of(copyInto(candidate, cacheDir.resolve(patch.fileName())));
          }
          if (entryDigest.equals(patch.runSha256())) {
            return Optional.of(copyInto(candidate, cacheDir.resolve(patch.runEntry())));
          }
        } finally {
          Files.deleteIfExists(candidate);
        }
      }
    }
    return Optional.empty();
  }

  private static Path copyInto(Path file, Path target) throws IOException {
    if (!file.equals(target)) {
      Files.copy(file, target, StandardCopyOption.REPLACE_EXISTING);
    }
    return target;
  }

  /**
   * Runs the patch into {@code installDir}. A zip is unpacked first: its installer ({@link GamePatch#runEntry()}),
   * checked against its own SHA-256. UserPatch's SetupAoC.exe is copied into the game folder, run from there as its
   * Readme says, and removed afterwards.
   */
  public void apply(GamePatch patch, Path file, Path installDir) throws IOException, InterruptedException {
    Path installer = isZip(file) ? extractInstaller(patch, file) : file;
    Path run = installer;
    if (patch.kind() == GamePatch.Kind.USERPATCH) {
      Files.createDirectories(installDir);
      run = installDir.resolve(patch.runEntry() != null ? patch.runEntry() : installer.getFileName().toString());
      copyInto(installer, run);
    }
    try {
      int exit = system.runInstaller(run, installerArguments(patch.kind(), system.windowsPath(installDir)));
      if (exit != 0) {
        throw new IOException(patch.name() + " setup failed (exit code " + exit + ")");
      }
      UPatchLanguage language = upatchLanguage;
      if ("ror".equals(patch.id()) && language != null && UPatchLanguage.isInstalled(installDir)) {
        language.apply(installDir);
      }
    } finally {
      if (!run.equals(installer)) {
        Files.deleteIfExists(run);
      }
    }
  }

  /** The zip's installer, written next to the zip in the cache. */
  private Path extractInstaller(GamePatch patch, Path zipFile) throws IOException {
    if (patch.runEntry() == null) {
      throw new IOException(zipFile.getFileName() + ": " + patch.name() + " has no installer to run inside a zip");
    }
    Files.createDirectories(cacheDir);
    Path target = cacheDir.resolve(patch.runEntry());
    try (ZipInputStream zip = new ZipInputStream(Files.newInputStream(zipFile))) {
      ZipEntry entry;
      while ((entry = zip.getNextEntry()) != null) {
        String name = entry.getName();
        String base = name.substring(name.lastIndexOf('/') + 1);
        if (entry.isDirectory() || name.startsWith("__MACOSX/") || !base.equalsIgnoreCase(patch.runEntry())) {
          continue;
        }
        Files.copy(zip, target, StandardCopyOption.REPLACE_EXISTING);
        if (patch.runSha256() != null && !patch.runSha256().equals(sha256(target))) {
          Files.deleteIfExists(target);
          throw new IOException(patch.runEntry() + " in " + zipFile.getFileName() + " is not the expected file");
        }
        return target;
      }
    }
    throw new IOException(zipFile.getFileName() + " has no " + patch.runEntry());
  }

  private static boolean isZip(Path file) throws IOException {
    try (InputStream in = Files.newInputStream(file)) {
      byte[] head = in.readNBytes(4);
      return head.length == 4 && head[0] == 'P' && head[1] == 'K' && head[2] == 3 && head[3] == 4;
    }
  }

  static String sha256(Path file) throws IOException {
    try (InputStream in = Files.newInputStream(file)) {
      MessageDigest digest = MessageDigest.getInstance("SHA-256");
      byte[] buffer = new byte[1 << 16];
      int read;
      while ((read = in.read(buffer)) > 0) {
        digest.update(buffer, 0, read);
      }
      return HexFormat.of().formatHex(digest.digest());
    } catch (NoSuchAlgorithmException e) {
      throw new IllegalStateException(e);
    }
  }

  private static String host(String url) {
    try {
      return URI.create(url).getHost();
    } catch (IllegalArgumentException e) {
      return url;
    }
  }
}
