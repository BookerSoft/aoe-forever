package com.faforever.client.fa;

import com.faforever.client.game.KnownFeaturedMod;

import java.io.IOException;
import java.io.Reader;
import java.io.Writer;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Properties;

/**
 * Wine settings for one of the Age of Empires games (AoE, RoR, AoE II, The Conquerors), kept in
 * {@code ~/.aoe-forever/wine-games.properties} as {@code <game>.<setting>=value}.
 *
 * <p>Two kinds of setting, after taf-arm64's Wine settings window:</p>
 * <ul>
 *   <li>Launch settings, set as environment variables on the launcher when that game is played
 *   ({@link #environment(boolean)}): large address aware, esync/msync, Metal HUD.</li>
 *   <li>Prefix settings, written once (on Save) as Wine per-application settings under
 *   {@code HKCU\Software\Wine\AppDefaults\<game exe>} ({@link #registryCommands(KnownFeaturedMod)}): Windows version,
 *   virtual desktop, Direct3D renderer for DirectDraw, and capturing the displays in full screen.</li>
 * </ul>
 */
public record WineGameSettings(boolean largeAddressAware, String windowsVersion, boolean virtualDesktop,
                               String desktopSize, String renderer, Sync sync, boolean captureDisplays,
                               boolean metalHud) {

  public enum Sync { NONE, ESYNC, MSYNC }

  static final String APP_DEFAULTS = "HKCU\\Software\\Wine\\AppDefaults\\";
  static final String DESKTOPS = "HKCU\\Software\\Wine\\Explorer\\Desktops";

  public WineGameSettings {
    windowsVersion = windowsVersion == null ? "" : windowsVersion.trim();
    desktopSize = desktopSize == null || !desktopSize.trim().matches("\\d{3,5}x\\d{3,5}") ? "1024x768" : desktopSize.trim();
    renderer = renderer == null ? "" : renderer.trim();
    sync = sync == null ? Sync.NONE : sync;
  }

  /**
   * Defaults: large address aware on for every game (AoE needs more than 512 MB at 4K, and it does the others no
   * harm), everything else as Wine has it. The virtual desktop size, if turned on, starts at each game's usual
   * resolution: 800x600 for AoE / RoR, 1024x768 for AoE II.
   */
  public static WineGameSettings defaults(KnownFeaturedMod game) {
    String size = game == KnownFeaturedMod.AOK || game == KnownFeaturedMod.AOC ? "1024x768" : "800x600";
    return new WineGameSettings(true, "", false, size, "", Sync.NONE, false, false);
  }

  public static Path file() {
    return Paths.get(System.getProperty("user.home"), ".aoe-forever", "wine-games.properties");
  }

  public static WineGameSettings load(KnownFeaturedMod game) {
    return load(file(), game);
  }

  static WineGameSettings load(Path file, KnownFeaturedMod game) {
    return fromProperties(read(file), game);
  }

  static WineGameSettings fromProperties(Properties properties, KnownFeaturedMod game) {
    WineGameSettings d = defaults(game);
    String p = game.getTechnicalName() + ".";
    Sync sync;
    try {
      sync = Sync.valueOf(properties.getProperty(p + "sync", d.sync.name()).trim().toUpperCase(Locale.ROOT));
    } catch (IllegalArgumentException e) {
      sync = d.sync;
    }
    return new WineGameSettings(
        bool(properties, p + "largeAddressAware", d.largeAddressAware),
        properties.getProperty(p + "windowsVersion", d.windowsVersion),
        bool(properties, p + "virtualDesktop", d.virtualDesktop),
        properties.getProperty(p + "desktopSize", d.desktopSize),
        properties.getProperty(p + "renderer", d.renderer),
        sync,
        bool(properties, p + "captureDisplays", d.captureDisplays),
        bool(properties, p + "metalHud", d.metalHud));
  }

  public void save(KnownFeaturedMod game) throws IOException {
    save(file(), game);
  }

  /** Saves this game's settings, keeping the other games' settings in the file. */
  void save(Path file, KnownFeaturedMod game) throws IOException {
    Properties properties = read(file);
    toProperties(properties, game);
    Files.createDirectories(file.getParent());
    try (Writer writer = Files.newBufferedWriter(file, StandardCharsets.UTF_8)) {
      properties.store(writer, "AoE Forever: Wine settings per game (Settings > Wine settings)");
    }
  }

  void toProperties(Properties properties, KnownFeaturedMod game) {
    String p = game.getTechnicalName() + ".";
    properties.setProperty(p + "largeAddressAware", String.valueOf(largeAddressAware));
    properties.setProperty(p + "windowsVersion", windowsVersion);
    properties.setProperty(p + "virtualDesktop", String.valueOf(virtualDesktop));
    properties.setProperty(p + "desktopSize", desktopSize);
    properties.setProperty(p + "renderer", renderer);
    properties.setProperty(p + "sync", sync.name().toLowerCase(Locale.ROOT));
    properties.setProperty(p + "captureDisplays", String.valueOf(captureDisplays));
    properties.setProperty(p + "metalHud", String.valueOf(metalHud));
  }

  /** The environment variables for a launch of this game, in a stable order. Metal only applies on macOS. */
  public Map<String, String> environment(boolean mac) {
    Map<String, String> env = new LinkedHashMap<>();
    if (largeAddressAware) {
      env.put("WINE_LARGE_ADDRESS_AWARE", "1");
    }
    switch (sync) {
      case ESYNC -> env.put("WINEESYNC", "1");
      case MSYNC -> env.put("WINEMSYNC", "1");
      default -> { }
    }
    if (mac && metalHud) {
      env.put("MTL_HUD_ENABLED", "1");
    }
    return env;
  }

  /** The exe name Wine's per-application settings are keyed on (lower case; Wine matches it ignoring case). */
  public static String appDefaultsExe(KnownFeaturedMod game) {
    return game.getExecutableFileName().toLowerCase(Locale.ROOT);
  }

  /** The virtual desktop's name for this game. */
  static String desktopName(KnownFeaturedMod game) {
    return "AoEForever-" + game.getTechnicalName();
  }

  /**
   * The {@code wine reg} commands (arguments after "reg") that write the prefix settings for this game. A setting
   * left at Wine's default is deleted, so the game follows the prefix-wide setting; deleting a value that is not
   * there fails harmlessly.
   */
  public List<List<String>> registryCommands(KnownFeaturedMod game) {
    String app = APP_DEFAULTS + appDefaultsExe(game);
    List<List<String>> commands = new ArrayList<>();
    commands.add(windowsVersion.isEmpty() ? delete(app, "Version") : add(app, "Version", windowsVersion));
    commands.add(renderer.isEmpty() ? delete(app + "\\Direct3D", "renderer") : add(app + "\\Direct3D", "renderer", renderer));
    if (virtualDesktop) {
      commands.add(add(DESKTOPS, desktopName(game), desktopSize));
      commands.add(add(app + "\\Explorer", "Desktop", desktopName(game)));
    } else {
      commands.add(delete(app + "\\Explorer", "Desktop"));
    }
    commands.add(captureDisplays ? add(app + "\\Mac Driver", "CaptureDisplaysForFullscreen", "y")
        : delete(app + "\\Mac Driver", "CaptureDisplaysForFullscreen"));
    return commands;
  }

  private static List<String> add(String key, String name, String data) {
    return List.of("add", key, "/v", name, "/t", "REG_SZ", "/d", data, "/f");
  }

  private static List<String> delete(String key, String name) {
    return List.of("delete", key, "/v", name, "/f");
  }

  private static boolean bool(Properties properties, String key, boolean fallback) {
    String value = properties.getProperty(key);
    return value == null ? fallback : Boolean.parseBoolean(value.trim());
  }

  private static Properties read(Path file) {
    Properties properties = new Properties();
    if (Files.isRegularFile(file)) {
      try (Reader reader = Files.newBufferedReader(file, StandardCharsets.UTF_8)) {
        properties.load(reader);
      } catch (IOException | IllegalArgumentException e) {
        return new Properties();
      }
    }
    return properties;
  }
}
