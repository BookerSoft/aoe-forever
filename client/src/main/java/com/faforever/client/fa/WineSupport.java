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
 * a wine found in Tequila, Wine Stable or Homebrew, else "wine" on the PATH.
 * The prefix is the first of: WINEPREFIX, {@code prefix=} in that file, the only Tequila bottle.
 * WINE_LARGE_ADDRESS_AWARE=1 is set unless the environment already sets it: the games need
 * more than 512 MB at 4K.</p>
 */
@Slf4j
public final class WineSupport {
  private static final Path CONFIG_DIR = Paths.get(System.getProperty("user.home"), ".aoe-forever");
  private static final Path CONFIG_FILE = CONFIG_DIR.resolve("wine.properties");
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
          .or(WineSupport::detectTequilaBottle);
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
    if (!needsWine()) {
      return;
    }
    Map<String, String> environment = processBuilder.environment();
    winePrefix().ifPresent(prefix -> environment.put("WINEPREFIX", prefix));
    environment.putIfAbsent("WINE_LARGE_ADDRESS_AWARE", "1");
    environment.putIfAbsent("WINEDEBUG", "-all");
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
        "# The wine binary. Default: AOEF_WINE, else Tequila's, Wine Stable's or Homebrew's wine, else wine on the PATH.",
        "#wine=/Applications/Wine Stable.app/Contents/Resources/wine/bin/wine",
        "#",
        "# The Wine prefix (bottle) the games are installed in. Default: WINEPREFIX, else the only Tequila bottle.",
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

  private static Optional<String> detectTequilaBottle() {
    Path bottles = TEQUILA_CONTAINER.resolve("Bottles");
    if (!Files.isDirectory(bottles)) {
      return Optional.empty();
    }
    List<Path> found = new ArrayList<>();
    try (Stream<Path> children = Files.list(bottles)) {
      children.filter(path -> Files.isRegularFile(path.resolve("system.reg"))).forEach(found::add);
    } catch (IOException | UncheckedIOException e) {
      log.debug("Could not list {}", bottles, e);
    }
    if (found.size() == 1) {
      return Optional.of(found.get(0).toString());
    }
    if (found.size() > 1) {
      log.warn("{} Tequila bottles found; set prefix= in {} to choose one", found.size(), CONFIG_FILE);
    }
    return Optional.empty();
  }
}
