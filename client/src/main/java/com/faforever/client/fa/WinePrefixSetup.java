package com.faforever.client.fa;

import com.faforever.client.game.KnownFeaturedMod;
import lombok.extern.slf4j.Slf4j;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.function.Consumer;

/**
 * Gets a Wine prefix ready for the Age of Empires games: creates it (wineboot, without the Mono/Gecko prompts) and
 * installs Microsoft's DirectPlay with winetricks, as the games host and join through DirectPlay and Wine's builtin
 * dplayx cannot start them from a lobby. Also installs Microsoft .NET Framework 4.8 (winetricks dotnet48), which
 * UPatch HD's tools need (4.8 or older; Wine Mono does not run them). Then writes each game's per-application settings ({@link WineGameSettings}).
 * Same steps as taf-arm64's app launcher and "Set up Wine" window.
 */
@Slf4j
public final class WinePrefixSetup {

  private static volatile boolean checkedThisRun;

  private WinePrefixSetup() {
  }

  /**
   * Once per client run, before the first Wine launch: when the client uses its own prefix (~/.wine-aoef-cx with
   * the bundled wine, ~/.wine-aoef with another), create it if needed and install native DirectPlay if it is
   * missing. A bottle chosen with WINEPREFIX or prefix= is left alone (Settings > Wine settings can still set it up). Blocks: the first time this downloads DirectX's redistributable (~100 MB).
   */
  public static synchronized void ensureReadyOnce() {
    if (checkedThisRun || !WineSupport.needsWine()) {
      return;
    }
    checkedThisRun = true;
    moveOldBundledPrefix();
    if (!WineSupport.usesDefaultPrefix()) {
      return;
    }
    Path prefix = prefix();
    if (Files.isRegularFile(prefix.resolve("system.reg")) && hasNativeDirectPlay(prefix) && hasDotNetFramework(prefix)) {
      return;
    }
    log.info("Setting up the Wine prefix {} (first run)", prefix);
    if (!setUp(line -> log.info("[wine setup] {}", line))) {
      log.warn("Wine prefix setup did not finish; hosting and joining may not work. See Settings > Wine settings.");
    }
  }

  /** The bundled wine's prefix used to be ~/.aoe-forever/wine-prefix: move it to ~/.wine-aoef-cx once. */
  private static void moveOldBundledPrefix() {
    if (Files.isDirectory(WineSupport.OLD_BUNDLED_PREFIX) && !Files.exists(WineSupport.BUNDLED_PREFIX)) {
      try {
        Files.move(WineSupport.OLD_BUNDLED_PREFIX, WineSupport.BUNDLED_PREFIX);
        log.info("Moved the Wine prefix {} to {}", WineSupport.OLD_BUNDLED_PREFIX, WineSupport.BUNDLED_PREFIX);
        WineSupport.reload();
      } catch (IOException e) {
        log.warn("Could not move {} to {}", WineSupport.OLD_BUNDLED_PREFIX, WineSupport.BUNDLED_PREFIX, e);
      }
    }
  }

  public static Path prefix() {
    return Paths.get(WineSupport.winePrefix().orElse(Paths.get(System.getProperty("user.home"), ".wine").toString()));
  }

  /**
   * True if the prefix has Microsoft's dplayx.dll. Wine's builtin DLLs carry "Wine builtin DLL" at offset 0x40 of
   * their DOS stub; the native one does not. A 64-bit prefix keeps 32-bit DLLs in syswow64.
   */
  public static boolean hasNativeDirectPlay(Path prefix) {
    return isNativeDll(prefix, "dplayx.dll");
  }

  /** The winetricks verb for the .NET Framework that UPatch HD needs (4.8 or older). */
  public static final String DOTNET_VERB = "dotnet48";

  /**
   * True if winetricks installed a Microsoft .NET Framework 4.x (dotnet40 to dotnet48) into the prefix, as logged in
   * its winetricks.log. Wine Mono does not count: UPatch HD's tools need Microsoft's runtime.
   */
  public static boolean hasDotNetFramework(Path prefix) {
    Path log = prefix.resolve("winetricks.log");
    if (!Files.isRegularFile(log)) {
      return false;
    }
    try {
      return Files.readAllLines(log, StandardCharsets.ISO_8859_1).stream()
          .map(String::trim)
          .anyMatch(verb -> verb.matches("dotnet4(0|5|52|6|61|62|7|71|72|8)"));
    } catch (IOException e) {
      return false;
    }
  }

  /** True if the prefix's 32-bit system folder holds a non-Wine copy of {@code dllName}. */
  public static boolean isNativeDll(Path prefix, String dllName) {
    Path windows = prefix.resolve("drive_c").resolve("windows");
    Path dll = Files.isDirectory(windows.resolve("syswow64"))
        ? windows.resolve("syswow64").resolve(dllName) : windows.resolve("system32").resolve(dllName);
    if (!Files.isRegularFile(dll)) {
      return false;
    }
    try (InputStream in = Files.newInputStream(dll)) {
      byte[] head = in.readNBytes(0x60);
      return head.length >= 0x50 && !new String(head, 0x40, 16, StandardCharsets.ISO_8859_1).startsWith("Wine builtin DLL");
    } catch (IOException e) {
      return false;
    }
  }

  /**
   * Creates the prefix if needed and installs native DirectPlay and .NET Framework 4.8 if missing. Returns true if
   * all are done.
   */
  public static boolean setUp(Consumer<String> output) {
    Path prefix = prefix();
    try {
      if (!Files.isRegularFile(prefix.resolve("system.reg"))) {
        output.accept("Creating the Wine prefix " + prefix + " ...");
        Files.createDirectories(prefix);
        int exit = run(List.of(WineSupport.wineBinary(), "wineboot", "-u"), Map.of("WINEDLLOVERRIDES", "mscoree,mshtml="), output);
        waitForWineserver(output);
        if (exit != 0) {
          output.accept("wineboot failed (exit " + exit + ")");
          return false;
        }
      }
      ensureIndeoCodec(prefix, output);
      Optional<Path> winetricks = WineSupport.winetricks();
      boolean directPlay = hasNativeDirectPlay(prefix);
      if (directPlay) {
        output.accept("DirectPlay: Microsoft's DirectPlay is installed.");
      } else if (winetricks.isEmpty()) {
        output.accept("No winetricks found: install it (brew install winetricks) to set up DirectPlay and .NET.");
        return false;
      } else {
        output.accept("Installing DirectPlay with winetricks (downloads DirectX's redistributable the first time) ...");
        int exit = runWinetricks(winetricks.get(), List.of("-q", "--unattended", "directplay"), output);
        directPlay = exit == 0 && hasNativeDirectPlay(prefix);
        output.accept(directPlay ? "DirectPlay installed." : "winetricks directplay failed (exit " + exit + ").");
      }
      boolean dotNet = hasDotNetFramework(prefix);
      if (dotNet) {
        output.accept(".NET Framework: installed (for UPatch HD).");
      } else if (winetricks.isPresent()) {
        output.accept("Installing .NET Framework 4.8 with winetricks " + DOTNET_VERB
            + " for UPatch HD (downloads ~120 MB and takes several minutes the first time) ...");
        int exit = runWinetricks(winetricks.get(), List.of("-q", "--unattended", DOTNET_VERB), output);
        dotNet = exit == 0 && hasDotNetFramework(prefix);
        output.accept(dotNet ? ".NET Framework 4.8 installed." : "winetricks " + DOTNET_VERB + " failed (exit " + exit + ").");
      }
      return directPlay && dotNet;
    } catch (IOException e) {
      output.accept("Wine setup failed: " + e.getMessage());
      return false;
    } catch (InterruptedException e) {
      Thread.currentThread().interrupt();
      return false;
    }
  }

  /**
   * Runs winetricks with the client's wine and prefix (Settings > Wine settings > Winetricks), e.g.
   * {@code ["-q", "vcrun6"]} or {@code ["list-installed"]}. Waits for the wineserver to exit afterwards.
   *
   * @return winetricks' exit code, or -1 when no winetricks is found
   */
  public static int winetricks(List<String> args, Consumer<String> output) throws IOException, InterruptedException {
    Optional<Path> winetricks = WineSupport.winetricks();
    if (winetricks.isEmpty()) {
      output.accept("No winetricks found: install it (brew install winetricks).");
      return -1;
    }
    Path prefix = prefix();
    if (!Files.isRegularFile(prefix.resolve("system.reg")) && !setUp(output)) {
      output.accept("The Wine prefix " + prefix + " could not be set up.");
      return -1;
    }
    return runWinetricks(winetricks.get(), args, output);
  }

  private static int runWinetricks(Path winetricks, List<String> args, Consumer<String> output)
      throws IOException, InterruptedException {
    Path wine = Paths.get(WineSupport.wineBinary());
    String bin = wine.getParent() == null ? "" : wine.getParent().toString();
    String path = bin + ":/opt/homebrew/bin:/usr/local/bin:" + System.getenv().getOrDefault("PATH", "/usr/bin:/bin");
    List<String> command = new ArrayList<>();
    command.add(winetricks.toString());
    command.addAll(args);
    int exit = run(command,
        Map.of("WINE", wine.toString(), "WINESERVER", bin.isEmpty() ? "wineserver" : bin + "/wineserver", "PATH", path),
        output);
    waitForWineserver(output);
    return exit;
  }

  /**
   * AoE II's videos (intro logos, campaign cinematics) are Indeo 5 (IV50). Its setup copies Intel's ir50_32.dll into
   * the 32-bit system folder, but Wine only uses it once VIDC.IV50 is in the 32-bit Drivers32 key; without that, the
   * game shows an MCI error ("cannot load driver") for each video. Wine's own ir50_32 needs a GStreamer plugin that
   * the bundled wines lack. Does nothing when no native ir50_32.dll is installed.
   */
  public static void ensureIndeoCodec(Path prefix, Consumer<String> output) throws IOException, InterruptedException {
    if (!isNativeDll(prefix, "ir50_32.dll")) {
      return;
    }
    int exit = run(List.of(WineSupport.wineBinary(), "reg", "add",
        "HKLM\\Software\\Microsoft\\Windows NT\\CurrentVersion\\Drivers32",
        "/v", "VIDC.IV50", "/d", "ir50_32.dll", "/f", "/reg:32"), Map.of(), line -> log.debug("[wine reg] {}", line));
    run(List.of(WineSupport.wineBinary(), "reg", "add", "HKCU\\Software\\Wine\\DllOverrides",
        "/v", "ir50_32", "/d", "native,builtin", "/f"), Map.of(), line -> log.debug("[wine reg] {}", line));
    output.accept(exit == 0 ? "Indeo video codec (AoE II videos): registered." : "Registering the Indeo video codec failed (exit " + exit + ").");
  }

  /** Writes a game's per-application Wine settings into the prefix with {@code wine reg}. */
  public static void applyGameSettings(KnownFeaturedMod game, WineGameSettings settings, Consumer<String> output)
      throws IOException, InterruptedException {
    if (game == KnownFeaturedMod.AOK || game == KnownFeaturedMod.AOC) {
      ensureIndeoCodec(prefix(), output);
    }
    for (List<String> args : settings.registryCommands(game)) {
      List<String> command = new ArrayList<>();
      command.add(WineSupport.wineBinary());
      command.add("reg");
      command.addAll(args);
      int exit = run(command, Map.of(), line -> log.debug("[wine reg] {}", line));
      if (exit != 0 && "add".equals(args.get(0))) {
        output.accept("wine reg " + String.join(" ", args) + " failed (exit " + exit + ")");
      }
    }
  }

  private static void waitForWineserver(Consumer<String> output) throws IOException, InterruptedException {
    Path wine = Paths.get(WineSupport.wineBinary());
    if (wine.getParent() != null && Files.isExecutable(wine.getParent().resolve("wineserver"))) {
      run(List.of(wine.getParent().resolve("wineserver").toString(), "-w"), Map.of(), output);
    }
  }

  private static int run(List<String> command, Map<String, String> extraEnvironment, Consumer<String> output)
      throws IOException, InterruptedException {
    ProcessBuilder builder = new ProcessBuilder(command).redirectErrorStream(true);
    WineSupport.configure(builder);
    builder.environment().putAll(extraEnvironment);
    Process process = builder.start();
    try (BufferedReader reader = new BufferedReader(new InputStreamReader(process.getInputStream(), StandardCharsets.UTF_8))) {
      String line;
      while ((line = reader.readLine()) != null) {
        output.accept(line);
      }
    }
    return process.waitFor();
  }
}
