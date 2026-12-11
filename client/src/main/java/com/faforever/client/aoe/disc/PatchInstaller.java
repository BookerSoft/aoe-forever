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
   * The unattended switches. Inno Setup: /DIR points it at the folder we installed to. UserPatch (SetupAoC.exe,
   * options read from its binary): -i installs its default features without the window, -g: is the game folder
   * (else it uses the Age of Kings registry key).
   */
  static List<String> installerArguments(GamePatch.Kind kind, String installDirWindows) {
    return switch (kind) {
      case INNO -> List.of("/SILENT", "/SUPPRESSMSGBOXES", "/NORESTART", "/SP-", "/DIR=" + installDirWindows);
      case USERPATCH -> List.of("-i", "-g:" + installDirWindows);
    };
  }

  private final SystemIntegration system;
  private final HttpClient http;
  private final Path cacheDir;

  public PatchInstaller(SystemIntegration system, Path cacheDir) {
    this(system, HttpClient.newBuilder().followRedirects(HttpClient.Redirect.NORMAL)
        .connectTimeout(Duration.ofSeconds(30)).build(), cacheDir);
  }

  PatchInstaller(SystemIntegration system, HttpClient http, Path cacheDir) {
    this.system = system;
    this.http = http;
    this.cacheDir = cacheDir;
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
    Path target = cacheDir.resolve(patch.fileName());
    if (Files.isRegularFile(target) && patch.sha256().equals(sha256(target))) {
      return target;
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
        if (useFile(patch, part, target)) {
          return target;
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
   * A file the user downloaded themselves: the installer or a .zip holding it. Returns the installer, copied into
   * the cache, or throws if it is not this patch.
   */
  public Path fromFile(GamePatch patch, Path chosen) throws IOException {
    Files.createDirectories(cacheDir);
    Path target = cacheDir.resolve(patch.fileName());
    if (!useFile(patch, chosen, target)) {
      throw new IOException(chosen.getFileName() + " is not " + patch.name() + " (" + patch.fileName() + ")");
    }
    return target;
  }

  /** Copies {@code file}, or the matching .exe inside it if it is a zip, to {@code target} if its digest matches. */
  boolean useFile(GamePatch patch, Path file, Path target) throws IOException {
    if (isZip(file)) {
      try (ZipInputStream zip = new ZipInputStream(Files.newInputStream(file))) {
        ZipEntry entry;
        while ((entry = zip.getNextEntry()) != null) {
          if (entry.isDirectory() || !entry.getName().toLowerCase(Locale.ROOT).endsWith(".exe")) {
            continue;
          }
          Path candidate = Files.createTempFile(cacheDir, "patch", ".exe");
          try {
            Files.copy(zip, candidate, StandardCopyOption.REPLACE_EXISTING);
            if (patch.sha256().equals(sha256(candidate))) {
              Files.move(candidate, target, StandardCopyOption.REPLACE_EXISTING);
              return true;
            }
          } finally {
            Files.deleteIfExists(candidate);
          }
        }
      }
      return false;
    }
    if (!patch.sha256().equals(sha256(file))) {
      return false;
    }
    if (!file.equals(target)) {
      Files.copy(file, target, StandardCopyOption.REPLACE_EXISTING);
    }
    return true;
  }

  /** Runs the installer into {@code installDir}. */
  public void apply(GamePatch patch, Path installer, Path installDir) throws IOException, InterruptedException {
    int exit = system.runInstaller(installer, installerArguments(patch.kind(), system.windowsPath(installDir)));
    if (exit != 0) {
      throw new IOException(patch.name() + " setup failed (exit code " + exit + ")");
    }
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
