package com.faforever.client.aoe.disc;

import com.faforever.client.fa.WinePrefixSetup;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.DirectoryStream;
import java.nio.file.FileStore;
import java.nio.file.Files;
import java.nio.file.LinkOption;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.concurrent.TimeUnit;

/**
 * macOS and Linux: the games run in a Wine prefix (bottle). Files go under its drive_c, registry values are imported
 * with that prefix's {@code wine reg}, and the disc gets a drive letter of type cdrom when none maps it yet.
 */
final class WineIntegration implements SystemIntegration {

  private final Path prefix;
  private final String wineBinary;
  private final List<String> warnings = new ArrayList<>();

  WineIntegration(Path prefix, String wineBinary) {
    this.prefix = prefix;
    this.wineBinary = wineBinary;
  }

  /** The prefix the lobby runs the games in (Settings > Wine settings, the bundled prefix or WINEPREFIX). */
  static WineIntegration fromEnvironment(String wineBinary) {
    return new WineIntegration(WinePrefixSetup.prefix(), wineBinary);
  }

  Path getPrefix() {
    return prefix;
  }

  private Path driveC() {
    return prefix.resolve("drive_c");
  }

  private boolean is64BitPrefix() {
    return Files.isDirectory(driveC().resolve("windows").resolve("syswow64"));
  }

  @Override
  public Path defaultInstallDir(DiscGame game) {
    Path programFiles = driveC().resolve("Program Files (x86)");
    if (!Files.isDirectory(programFiles)) {
      programFiles = driveC().resolve("Program Files");
    }
    return programFiles.resolve("Microsoft Games").resolve(game.getFolderName());
  }

  /** Drive letter (lower case, e.g. "d:") to the real folder it maps to. */
  Map<String, Path> driveMappings() {
    Map<String, Path> drives = new HashMap<>();
    Path dosdevices = prefix.resolve("dosdevices");
    if (!Files.isDirectory(dosdevices)) {
      drives.put("c:", driveC());
      return drives;
    }
    try (DirectoryStream<Path> entries = Files.newDirectoryStream(dosdevices)) {
      for (Path entry : entries) {
        String name = entry.getFileName().toString().toLowerCase(Locale.ROOT);
        if (!name.matches("[a-z]:")) {
          continue;
        }
        try {
          drives.put(name, entry.toRealPath());
        } catch (IOException ignored) {
          // dangling link: an unmounted drive
        }
      }
    } catch (IOException ignored) {
      // fall through with what we have
    }
    return drives;
  }

  @Override
  public String windowsPath(Path path) throws IOException {
    Path real = realPathOfExistingParent(path.toAbsolutePath().normalize());
    String best = null;
    int bestLength = -1;
    for (Map.Entry<String, Path> drive : driveMappings().entrySet()) {
      Path target = drive.getValue();
      if (real.startsWith(target) && target.getNameCount() > bestLength) {
        best = drive.getKey();
        bestLength = target.getNameCount();
      }
    }
    if (best == null) {
      // Wine maps Z: to / by default
      return "Z:" + real.toString().replace('/', '\\');
    }
    Path target = driveMappings().get(best);
    String rest = target.relativize(real).toString().replace('/', '\\');
    return best.toUpperCase(Locale.ROOT) + "\\" + rest;
  }

  /** Resolves symlinks (e.g. /Volumes on macOS) for the longest existing part of {@code path}. */
  private static Path realPathOfExistingParent(Path path) throws IOException {
    Path existing = path;
    List<Path> missing = new ArrayList<>();
    while (existing != null && !Files.exists(existing)) {
      missing.add(0, existing.getFileName());
      existing = existing.getParent();
    }
    if (existing == null) {
      return path;
    }
    Path real = existing.toRealPath();
    for (Path segment : missing) {
      real = real.resolve(segment);
    }
    return real;
  }

  @Override
  public String discWindowsPath(Path discFolder, RegistryFile registry) throws IOException {
    Path folder = discFolder.toRealPath();
    Path mountRoot = mountRoot(folder);
    Optional<String> letter = driveMappings().entrySet().stream()
        .filter(e -> e.getValue().equals(mountRoot))
        .map(Map.Entry::getKey)
        .sorted()
        .findFirst();
    if (letter.isEmpty() && !mountRoot.equals(folder.getRoot())) {
      letter = mapCdDrive(mountRoot, registry);
    }
    if (letter.isEmpty()) {
      String path = windowsPath(folder);
      return path.endsWith("\\") ? path : path + "\\";
    }
    String rest = mountRoot.relativize(folder).toString().replace('/', '\\');
    return letter.get().toUpperCase(Locale.ROOT) + "\\" + (rest.isEmpty() ? "" : rest + "\\");
  }

  /** The top folder of the file system (volume) that holds {@code folder}. */
  private static Path mountRoot(Path folder) throws IOException {
    FileStore store = Files.getFileStore(folder);
    Path current = folder;
    while (current.getParent() != null) {
      FileStore parentStore;
      try {
        parentStore = Files.getFileStore(current.getParent());
      } catch (IOException e) {
        break;
      }
      if (!parentStore.equals(store)) {
        break;
      }
      current = current.getParent();
    }
    return current;
  }

  private Optional<String> mapCdDrive(Path mountRoot, RegistryFile registry) throws IOException {
    Path dosdevices = prefix.resolve("dosdevices");
    if (!Files.isDirectory(dosdevices)) {
      return Optional.empty();
    }
    for (char c = 'd'; c <= 'y'; c++) {
      String name = c + ":";
      Path link = dosdevices.resolve(name);
      if (Files.exists(link, LinkOption.NOFOLLOW_LINKS)) {
        continue;
      }
      Files.createSymbolicLink(link, mountRoot);
      // without this Wine reports a fixed disk and the original executables' CD check fails
      registry.unredirectedString(RegistryFile.Hive.HKLM, "Software\\Wine\\Drives", name, "cdrom");
      return Optional.of(name);
    }
    return Optional.empty();
  }

  @Override
  public void importRegistry(RegistryFile registry) throws IOException, InterruptedException {
    // reg.exe opens the file through Wine, so put it on C: and pass its Windows path
    Path temp = driveC().resolve("windows").resolve("temp");
    Files.createDirectories(temp);
    Path file = temp.resolve("aoef-disc-install.reg");
    Files.write(file, registry.renderBytes(is64BitPrefix()));
    String windowsFile = "C:\\windows\\temp\\aoef-disc-install.reg";

    ProcessBuilder builder = new ProcessBuilder(wineBinary, "reg", "import", windowsFile).redirectErrorStream(true);
    builder.environment().put("WINEPREFIX", prefix.toString());
    builder.environment().putIfAbsent("WINEDEBUG", "-all");
    com.faforever.client.os.HostLocale.applyTo(builder.environment());
    Process process = builder.start();
    String output = new String(process.getInputStream().readAllBytes(), StandardCharsets.UTF_8);
    if (!process.waitFor(5, TimeUnit.MINUTES)) {
      process.destroyForcibly();
      throw new IOException("wine reg import timed out");
    }
    if (process.exitValue() != 0) {
      throw new IOException("wine reg import failed (exit " + process.exitValue() + "): " + output.strip());
    }
    Files.deleteIfExists(file);
  }

  @Override
  public void installFont(Path fontFile, RegistryFile registry) throws IOException {
    Path fonts = driveC().resolve("windows").resolve("Fonts");
    String name = fontFile.getFileName().toString();
    if (CaseInsensitivePaths.find(fonts, name).isPresent()) {
      return;
    }
    Files.createDirectories(fonts);
    Path target = fonts.resolve(name);
    Files.copy(fontFile, target, StandardCopyOption.REPLACE_EXISTING);
    target.toFile().setWritable(true);
  }

  /** The prefix's folder for 32-bit DLLs: syswow64 in a 64-bit prefix. */
  private Path systemFolder32() {
    Path windows = driveC().resolve("windows");
    return Files.isDirectory(windows.resolve("syswow64")) ? windows.resolve("syswow64") : windows.resolve("system32");
  }

  @Override
  public boolean installVideoCodec(Path dll, String driverName, RegistryFile registry) throws IOException {
    Path system = systemFolder32();
    Files.createDirectories(system);
    String name = dll.getFileName().toString().toLowerCase(Locale.ROOT);
    Path target = CaseInsensitivePaths.find(system, name).orElse(system.resolve(name));
    if (!WinePrefixSetup.isNativeDll(prefix, name)) {
      // replaces Wine's builtin placeholder, which needs a GStreamer plugin the bundled wines lack
      if (Files.exists(target)) {
        target.toFile().setWritable(true);
      }
      Files.copy(dll, target, StandardCopyOption.REPLACE_EXISTING);
      target.toFile().setWritable(true);
    }
    registry.string(RegistryFile.Hive.HKLM, "Software\\Microsoft\\Windows NT\\CurrentVersion\\Drivers32", driverName,
            name)
        .unredirectedString(RegistryFile.Hive.HKCU, "Software\\Wine\\DllOverrides",
            name.replaceFirst("\\.dll$", ""), "native,builtin");
    return true;
  }

  @Override
  public int runInstaller(Path exe, List<String> arguments) throws IOException, InterruptedException {
    List<String> command = new ArrayList<>();
    command.add(wineBinary);
    command.add(exe.toString());
    command.addAll(arguments);
    ProcessBuilder builder = new ProcessBuilder(command).redirectErrorStream(true);
    if (exe.getParent() != null) {
      builder.directory(exe.getParent().toFile()); // UserPatch works on the folder it runs from
    }
    builder.environment().put("WINEPREFIX", prefix.toString());
    builder.environment().putIfAbsent("WINEDEBUG", "-all");
    com.faforever.client.os.HostLocale.applyTo(builder.environment());
    Process process = builder.start();
    Thread drain = new Thread(() -> {
      try {
        process.getInputStream().transferTo(java.io.OutputStream.nullOutputStream());
      } catch (IOException ignored) {
        // the process ended
      }
    }, "wine-installer-output");
    drain.setDaemon(true);
    drain.start();
    if (!process.waitFor(30, TimeUnit.MINUTES)) {
      process.destroyForcibly();
      throw new IOException(exe.getFileName() + " did not finish within 30 minutes");
    }
    return process.exitValue();
  }

  @Override
  public List<String> warnings() {
    List<String> result = new ArrayList<>(warnings);
    if (!hasNativeDirectPlay()) {
      result.add("Multiplayer needs Microsoft's DirectPlay in this Wine prefix: run \"winetricks directplay\" for "
          + prefix + ".");
    }
    return result;
  }

  /** Wine's built-in dplayx does not run these games' lobby launch; winetricks records the native one. */
  private boolean hasNativeDirectPlay() {
    if (WinePrefixSetup.hasNativeDirectPlay(prefix)) {
      return true;
    }
    Path log = prefix.resolve("winetricks.log");
    try {
      return Files.isRegularFile(log) && Files.readAllLines(log).stream().anyMatch(l -> l.trim().equals("directplay"));
    } catch (IOException e) {
      return false;
    }
  }
}
