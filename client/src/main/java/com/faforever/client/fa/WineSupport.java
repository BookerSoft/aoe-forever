package com.faforever.client.fa;

import lombok.extern.slf4j.Slf4j;

import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Properties;
import java.util.stream.Stream;

/**
 * AoE Forever: the launcher (talauncher.exe, gpgnet4ta.exe, replayer.exe) is a Windows build only.
 * On Linux and macOS it runs under Wine.
 *
 * <p>A macOS .app started from Finder gets no shell environment, so besides the environment
 * variables the Wine binary and the Wine prefix (bottle) can be set in
 * {@code ~/.aoe-forever/wine.properties}:</p>
 * <pre>
 * wine=/path/to/bin/wine
 * prefix=/path/to/bottle
 * </pre>
 *
 * <p>The Wine binary is the first of: the AOEF_WINE environment variable, {@code wine=} in that file,
 * the wine bundled in the app (AoE Wine CX, tools/macos/build-cx-wine.sh, in {@code <nativeDir>/wine}),
 * a wine found in Tequila, Wine Stable or Homebrew, else "wine" on the PATH.
 * The prefix is the first of: WINEPREFIX, {@code prefix=} in that file, else the client's own prefix, which it
 * creates: {@code ~/.wine-aoef-cx} with the bundled wine, {@code ~/.wine-aoef} with any other wine.
 * Per-game options (large address aware, sync, Metal HUD) come from {@link WineGameSettings}; without a game
 * WINE_LARGE_ADDRESS_AWARE=1 is set unless the environment already sets it: the games need more than 512 MB at 4K.</p>
 */
@Slf4j
public final class WineSupport {
  private static final Path CONFIG_DIR = Paths.get(System.getProperty("user.home"), ".aoe-forever");
  private static final Path CONFIG_FILE = CONFIG_DIR.resolve("wine.properties");
  /** The prefix the bundled wine (AoE Wine CX) uses when no other is configured. */
  public static final Path BUNDLED_PREFIX = Paths.get(System.getProperty("user.home"), ".wine-aoef-cx");
  /** The prefix any other wine uses when no other is configured. */
  public static final Path SYSTEM_WINE_PREFIX = Paths.get(System.getProperty("user.home"), ".wine-aoef");
  /** Where the bundled wine's prefix was before it moved to {@link #BUNDLED_PREFIX}. */
  static final Path OLD_BUNDLED_PREFIX = CONFIG_DIR.resolve("wine-prefix");
  private static final Path TEQUILA_CONTAINER = Paths.get(System.getProperty("user.home"),
      "Library", "Containers", "com.saifeddine.Tequila");

  private static volatile String cachedWine;
  private static volatile Optional<String> cachedPrefix;

  private WineSupport() {
  }

  public static boolean needsWine() {
    return !com.faforever.client.os.OperatingSystem.isWindows();
  }

  public static String wineBinary() {
    String env = System.getenv("AOEF_WINE");
    if (env != null && !env.isBlank()) {
      return env;
    }
    String wine = cachedWine;
    if (wine == null) {
      wine = Optional.ofNullable(config().getProperty("wine"))
          .filter(value -> !value.isBlank())
          .map(String::trim)
          .or(() -> bundledWineRoot().map(root -> root.resolve("bin").resolve("wine").toString()))
          .or(WineSupport::detectWine)
          .orElse("wine");
      log.info("Wine binary: {}", wine);
      cachedWine = wine;
    }
    return wine;
  }

  /** The Wine prefix (bottle) to use, or empty for Wine's default (~/.wine). */
  public static Optional<String> winePrefix() {
    String env = System.getenv("WINEPREFIX");
    if (env != null && !env.isBlank()) {
      return Optional.of(env);
    }
    Optional<String> prefix = cachedPrefix;
    if (prefix == null) {
      prefix = Optional.ofNullable(config().getProperty("prefix"))
          .filter(value -> !value.isBlank())
          .map(String::trim)
          .or(() -> Optional.of(defaultPrefix().toString()));
      log.info("Wine prefix: {}", prefix.orElse("(Wine default)"));
      cachedPrefix = prefix;
    }
    return prefix;
  }

  /** Adds the Wine binary to an empty command list when not on Windows. */
  public static void prefix(List<String> command) {
    if (needsWine()) {
      command.add(wineBinary());
    }
  }

  /** Sets the Wine environment (prefix, large address aware) on a process that runs under Wine. */
  public static void configure(ProcessBuilder processBuilder) {
    configure(processBuilder, null);
  }

  /**
   * Sets the Wine environment on a process that runs under Wine, with the Wine settings of {@code gameTechnical}
   * (aoe, ror, aok, aoc; see {@link WineGameSettings}) when it is one of the Age of Empires games. Everything the
   * launcher starts (DirectPlay starts the game from talauncher) inherits it.
   */
  public static void configure(ProcessBuilder processBuilder, String gameTechnical) {
    if (!needsWine()) {
      return;
    }
    Map<String, String> environment = processBuilder.environment();
    winePrefix().ifPresent(prefix -> environment.put("WINEPREFIX", prefix));
    if (usesBundledWine()) {
      // The bundled wine's FreeType is in wine/lib, found by its leaf name (see build-cx-wine.sh)
      String lib = bundledWineRoot().orElseThrow().resolve("lib").toString();
      String fallback = environment.get("DYLD_FALLBACK_LIBRARY_PATH");
      environment.put("DYLD_FALLBACK_LIBRARY_PATH",
          lib + (fallback == null || fallback.isBlank() ? "" : ":" + fallback) + ":/usr/lib");
    }
    com.faforever.client.game.KnownFeaturedMod game =
        gameTechnical == null ? null : com.faforever.client.game.KnownFeaturedMod.fromString(gameTechnical);
    if (game != null && game.isAgeOfEmpires()) {
      environment.remove("WINE_LARGE_ADDRESS_AWARE");
      WineGameSettings.load(game).environment(com.faforever.client.os.OperatingSystem.isMacOSX())
          .forEach(environment::put);
    } else {
      environment.putIfAbsent("WINE_LARGE_ADDRESS_AWARE", "1");
    }
    environment.putIfAbsent("WINEDEBUG", "-all");
    com.faforever.client.os.HostLocale.applyTo(environment);
  }

  /** AoE Wine CX in the app ({@code <nativeDir>/wine}), if this build has it. */
  public static Optional<Path> bundledWineRoot() {
    String nativeDir = System.getProperty("nativeDir");
    if (nativeDir == null || nativeDir.isBlank()) {
      return Optional.empty();
    }
    Path root = Paths.get(nativeDir).resolve("wine");
    return Files.isExecutable(root.resolve("bin").resolve("wine")) ? Optional.of(root) : Optional.empty();
  }

  /** The client's own prefix for the wine in use: {@link #BUNDLED_PREFIX} or {@link #SYSTEM_WINE_PREFIX}. */
  public static Path defaultPrefix() {
    return usesBundledWine() ? BUNDLED_PREFIX : SYSTEM_WINE_PREFIX;
  }

  /** True when no WINEPREFIX or prefix= is set, so the client owns (creates and sets up) the prefix. */
  public static boolean usesDefaultPrefix() {
    return winePrefix().map(prefix -> Paths.get(prefix).equals(defaultPrefix())).orElse(false);
  }

  /** True when the wine in use is the one bundled in the app. */
  public static boolean usesBundledWine() {
    return bundledWineRoot()
        .map(root -> root.resolve("bin").resolve("wine").toString().equals(wineBinary()))
        .orElse(false);
  }

  /**
   * winetricks: the app's ({@code Contents/MacOS/winetricks}, next to its launcher; older builds kept it in the
   * bundled wine's bin), else one from Homebrew or the system.
   */
  public static Optional<Path> winetricks() {
    String nativeDir = System.getProperty("nativeDir");
    Optional<Path> bundled = Optional.ofNullable(nativeDir).filter(dir -> !dir.isBlank())
        .map(dir -> Paths.get(dir).toAbsolutePath().getParent())
        .map(Path::getParent)
        .map(contents -> contents.resolve("MacOS").resolve("winetricks"))
        .filter(Files::isExecutable)
        .or(() -> bundledWineRoot().map(root -> root.resolve("bin").resolve("winetricks")).filter(Files::isExecutable));
    if (bundled.isPresent()) {
      return bundled;
    }
    List<Path> candidates = new ArrayList<>(List.of(Paths.get("/opt/homebrew/bin/winetricks"),
        Paths.get("/usr/local/bin/winetricks"), Paths.get("/usr/bin/winetricks")));
    return candidates.stream().filter(Files::isExecutable).findFirst();
  }

  /** The file holding wine= and prefix=. */
  public static Path configFile() {
    return CONFIG_FILE;
  }

  /** Forgets the cached wine binary and prefix, after wine.properties changed. */
  public static void reload() {
    cachedWine = null;
    cachedPrefix = null;
  }

  private static Properties config() {
    Properties properties = new Properties();
    if (!needsWine()) {
      return properties;
    }
    try {
      if (Files.isRegularFile(CONFIG_FILE)) {
        try (InputStream in = Files.newInputStream(CONFIG_FILE)) {
          properties.load(in);
        }
      } else {
        writeTemplate();
      }
    } catch (IOException | UncheckedIOException e) {
      log.warn("Could not read {}", CONFIG_FILE, e);
    }
    return properties;
  }

  private static void writeTemplate() throws IOException {
    Files.createDirectories(CONFIG_DIR);
    Files.writeString(CONFIG_FILE, String.join("\n",
        "# AoE Forever: Wine settings for running the launcher and the games on macOS / Linux.",
        "# Leave a line commented out to use the automatic choice.",
        "#",
        "# The wine binary. Default: AOEF_WINE, else the wine bundled in AoE Forever.app, else Tequila's, Wine Stable's",
        "# or Homebrew's wine, else wine on the PATH.",
        "#wine=/Applications/Wine Stable.app/Contents/Resources/wine/bin/wine",
        "#",
        "# The Wine prefix (bottle) the games are installed in. Default: WINEPREFIX, else the client creates its own:",
        "# ~/.wine-aoef-cx with the bundled wine, ~/.wine-aoef with any other wine.",
        "#prefix=/Users/me/Library/Containers/com.saifeddine.Tequila/Bottles/<bottle id>",
        ""), StandardCharsets.UTF_8);
  }

  private static Optional<String> detectWine() {
    String home = System.getProperty("user.home");
    List<Path> fixed = List.of(
        Paths.get("/Applications/Wine Stable.app/Contents/Resources/wine/bin/wine"),
        Paths.get("/Applications/Wine Devel.app/Contents/Resources/wine/bin/wine"),
        Paths.get("/Applications/Wine Staging.app/Contents/Resources/wine/bin/wine"),
        Paths.get("/opt/homebrew/bin/wine"),
        Paths.get("/usr/local/bin/wine"),
        Paths.get("/usr/bin/wine"));

    List<Path> tequilaRoots = List.of(
        Paths.get("/Applications/Tequila.app"),
        Paths.get(home, "Applications", "Tequila.app"),
        TEQUILA_CONTAINER.resolve("Data"));
    for (Path root : tequilaRoots) {
      Optional<String> found = findWineUnder(root);
      if (found.isPresent()) {
        return found;
      }
    }
    return fixed.stream().filter(Files::isExecutable).map(Path::toString).findFirst();
  }

  private static Optional<String> findWineUnder(Path root) {
    if (!Files.isDirectory(root)) {
      return Optional.empty();
    }
    try (Stream<Path> paths = Files.find(root, 10, (path, attributes) ->
        attributes.isRegularFile()
            && path.getFileName().toString().equals("wine")
            && path.getParent() != null
            && path.getParent().getFileName().toString().equals("bin")
            && !path.toString().contains("drive_c"))) {
      return paths.filter(Files::isExecutable).map(Path::toString).findFirst();
    } catch (IOException | UncheckedIOException e) {
      log.debug("Could not search {} for wine", root, e);
      return Optional.empty();
    }
  }

}
