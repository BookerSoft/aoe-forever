package com.faforever.client.game;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Optional;
import java.util.stream.Stream;

/**
 * What the Age of Empires games offer to play on, instead of Total Annihilation maps.
 *
 * <ul>
 *   <li>The built-in random map types, which each game generates itself when the game starts.</li>
 *   <li>Custom random map scripts ({@code .rms}) in the {@code Random} folder (AoE II only), played with the
 *       in-game map type "Custom".</li>
 *   <li>Scenarios in the {@code Scenario} folder: {@code .scn} for AoE and The Age of Kings, {@code .scx} for
 *       Rise of Rome and The Conquerors (each expansion also reads its base game's {@code .scn}).</li>
 * </ul>
 *
 * The lobby only names the choice: the host still picks the same map in the game's own setup screen, because
 * DirectPlay hands the game no map. These names are what the game list shows.
 */
public final class AoeMaps {

  /** Prefix of a hosted game's map name when the host plays one of the game's random map types. */
  public static final String RANDOM_MAP_PREFIX = "Random map: ";
  /** Prefix of a custom random map script's entry in the map type list. */
  public static final String CUSTOM_MAP_PREFIX = "Custom: ";

  /** Age of Empires and The Rise of Rome. */
  static final List<String> AOE_MAP_TYPES = List.of(
      "Small Islands", "Large Islands", "Coastal", "Continental", "Highland", "Inland",
      "Mediterranean", "Hill Country", "Narrows");

  /** Age of Empires II: The Age of Kings (patch 2.0a). */
  static final List<String> AOK_MAP_TYPES = List.of(
      "Arabia", "Archipelago", "Baltic", "Black Forest", "Coastal", "Continental", "Crater Lake", "Fortress",
      "Gold Rush", "Highland", "Islands", "Mediterranean", "Migration", "Rivers", "Team Islands", "Random");

  /** The Conquerors: The Age of Kings' maps plus its own. */
  static final List<String> AOC_MAP_TYPES = Stream.concat(
      AOK_MAP_TYPES.stream().filter(type -> !type.equals("Random")),
      Stream.of("Arena", "Ghost Lake", "Mongolia", "Nomad", "Oasis", "Salt Marsh", "Scandinavia", "Yucatan",
          "Random")).toList();

  private AoeMaps() {
  }

  public static boolean isAgeOfEmpires(String modTechnical) {
    KnownFeaturedMod mod = KnownFeaturedMod.fromString(modTechnical);
    return mod != null && mod.isAgeOfEmpires();
  }

  /** The game's built-in random map types, in its own order; empty for a game that is not Age of Empires. */
  public static List<String> randomMapTypes(String modTechnical) {
    KnownFeaturedMod mod = KnownFeaturedMod.fromString(modTechnical);
    if (mod == null) {
      return List.of();
    }
    return switch (mod) {
      case AOE, ROR -> AOE_MAP_TYPES;
      case AOK -> AOK_MAP_TYPES;
      case AOC -> AOC_MAP_TYPES;
      default -> List.of();
    };
  }

  /** The random map types followed by the custom random map scripts found in the game's folder. */
  public static List<String> mapTypes(String modTechnical, Path exeDirectory) {
    List<String> types = new ArrayList<>(randomMapTypes(modTechnical));
    customMapScripts(modTechnical, exeDirectory).forEach(name -> types.add(CUSTOM_MAP_PREFIX + name));
    return types;
  }

  /** The map name a game hosted on this map type is listed with. */
  public static String randomMapName(String mapType) {
    return RANDOM_MAP_PREFIX + mapType;
  }

  /** The map type in a hosted game's map name, if it names one. */
  public static Optional<String> mapTypeOf(String mapName) {
    if (mapName != null && mapName.startsWith(RANDOM_MAP_PREFIX)) {
      return Optional.of(mapName.substring(RANDOM_MAP_PREFIX.length()));
    }
    return Optional.empty();
  }

  /** The scenario file names (with extension) in the game's Scenario folder, sorted. */
  public static List<String> scenarios(String modTechnical, Path exeDirectory) {
    KnownFeaturedMod mod = KnownFeaturedMod.fromString(modTechnical);
    if (mod == null || !mod.isAgeOfEmpires()) {
      return List.of();
    }
    List<String> extensions = switch (mod) {
      case AOE, AOK -> List.of(".scn");
      default -> List.of(".scn", ".scx");
    };
    return listFiles(gameRoot(mod, exeDirectory), "Scenario", extensions);
  }

  /** The custom random map script names (with extension) in the game's Random folder: AoE II only. */
  public static List<String> customMapScripts(String modTechnical, Path exeDirectory) {
    KnownFeaturedMod mod = KnownFeaturedMod.fromString(modTechnical);
    if (mod != KnownFeaturedMod.AOK && mod != KnownFeaturedMod.AOC) {
      return List.of();
    }
    return listFiles(gameRoot(mod, exeDirectory), "Random", List.of(".rms"));
  }

  /**
   * The game's install folder. The Conquerors' exe sits in the age2_x1 folder of the Age of Kings install, but its
   * Scenario and Random folders are the Age of Kings install's.
   */
  static Path gameRoot(KnownFeaturedMod mod, Path exeDirectory) {
    if (exeDirectory == null) {
      return null;
    }
    if (mod == KnownFeaturedMod.AOC && exeDirectory.getFileName() != null
        && exeDirectory.getFileName().toString().equalsIgnoreCase("age2_x1") && exeDirectory.getParent() != null) {
      return exeDirectory.getParent();
    }
    return exeDirectory;
  }

  private static List<String> listFiles(Path root, String folderName, List<String> extensions) {
    Path folder = childIgnoringCase(root, folderName);
    if (folder == null) {
      return List.of();
    }
    try (Stream<Path> files = Files.list(folder)) {
      return files
          .filter(Files::isRegularFile)
          .map(path -> path.getFileName().toString())
          .filter(name -> extensions.stream().anyMatch(ext -> name.toLowerCase(Locale.ROOT).endsWith(ext)))
          .sorted(String.CASE_INSENSITIVE_ORDER)
          .toList();
    } catch (IOException e) {
      return List.of();
    }
  }

  /** The game's folders are spelled differently by different discs and patches (scenario, Scenario, SCENARIO). */
  private static Path childIgnoringCase(Path parent, String name) {
    if (parent == null || !Files.isDirectory(parent)) {
      return null;
    }
    Path direct = parent.resolve(name);
    if (Files.isDirectory(direct)) {
      return direct;
    }
    try (Stream<Path> children = Files.list(parent)) {
      return children
          .filter(Files::isDirectory)
          .filter(child -> child.getFileName().toString().equalsIgnoreCase(name))
          .findFirst()
          .orElse(null);
    } catch (IOException e) {
      return null;
    }
  }
}
