package com.faforever.client.aoe.disc;

import java.io.File;
import java.io.IOException;
import java.nio.file.DirectoryStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;

/**
 * Finds Age of Empires, Rise of Rome, Age of Kings and Conquerors discs among mounted drives. A game's setup folder is
 * identified the way the setup itself finds its files: the setup program plus GAME\EMPIRES.EXE (AoE), or
 * GAME\EMPIRESX.EXE (RoR), GAME\EMPIRES2.EXE (AoK) or GAME\AGE2_X1\AGE2_X1.EXE (AoC). Compilation
 * discs keep each game in a subfolder (e.g. {@code aoe1ror/uk}), so two levels below each root are searched too.
 */
public final class DiscLocator {

  private static final int SEARCH_DEPTH = 2;

  private DiscLocator() {
  }

  /** Mount points that may hold a disc on this OS. */
  public static List<Path> candidateRoots() {
    Set<Path> roots = new LinkedHashSet<>();
    String os = System.getProperty("os.name", "").toLowerCase(Locale.ROOT);
    if (os.contains("win")) {
      for (File root : File.listRoots()) {
        roots.add(root.toPath());
      }
    } else if (os.contains("mac")) {
      addChildren(roots, Paths.get("/Volumes"));
    } else {
      String user = System.getProperty("user.name", "");
      addChildren(roots, Paths.get("/media", user));
      addChildren(roots, Paths.get("/run/media", user));
      addChildren(roots, Paths.get("/media"));
      addChildren(roots, Paths.get("/mnt"));
      roots.add(Paths.get("/cdrom"));
    }
    return new ArrayList<>(roots);
  }

  private static void addChildren(Set<Path> roots, Path dir) {
    if (!Files.isDirectory(dir)) {
      return;
    }
    try (DirectoryStream<Path> children = Files.newDirectoryStream(dir)) {
      for (Path child : children) {
        if (Files.isDirectory(child)) {
          roots.add(child);
        }
      }
    } catch (IOException | SecurityException ignored) {
      // an unreadable mount point is not a disc we can install from
    }
  }

  /** Searches all {@link #candidateRoots()}. */
  public static List<GameDisc> findDiscs() {
    return findDiscs(candidateRoots());
  }

  public static List<GameDisc> findDiscs(List<Path> roots) {
    List<GameDisc> found = new ArrayList<>();
    for (Path root : roots) {
      search(root, 0, found);
    }
    return found;
  }

  private static void search(Path dir, int depth, List<GameDisc> found) {
    if (!Files.isDirectory(dir)) {
      return;
    }
    identify(dir).forEach(found::add);
    if (depth >= SEARCH_DEPTH) {
      return;
    }
    try (DirectoryStream<Path> children = Files.newDirectoryStream(dir)) {
      for (Path child : children) {
        String name = child.getFileName() == null ? "" : child.getFileName().toString();
        // the game's own folders never hold another setup; skip them and hidden/system folders
        if (name.equalsIgnoreCase("game") || name.startsWith(".") || name.startsWith("$")
            || name.equalsIgnoreCase("directx") || name.equalsIgnoreCase("system")) {
          continue;
        }
        if (Files.isDirectory(child) && !Files.isSymbolicLink(child)) {
          search(child, depth + 1, found);
        }
      }
    } catch (IOException | SecurityException ignored) {
      // unreadable folder: not ours
    }
  }

  /** The games whose setup lives directly in {@code dir}. */
  public static List<GameDisc> identify(Path dir) {
    List<GameDisc> games = new ArrayList<>();
    boolean aoeExe = CaseInsensitivePaths.find(dir, "GAME\\EMPIRES.EXE").isPresent();
    boolean aoeSetup = CaseInsensitivePaths.find(dir, "AOESETUP.EXE").isPresent()
        || CaseInsensitivePaths.find(dir, "SETUPENU.DLL").isPresent();
    boolean rorExe = CaseInsensitivePaths.find(dir, "GAME\\EMPIRESX.EXE").isPresent();
    if (aoeExe && aoeSetup) {
      games.add(new GameDisc(DiscGame.AOE, dir));
    }
    if (rorExe) {
      games.add(new GameDisc(DiscGame.ROR, dir));
    }
    // Age of Empires II discs keep most files in a cabinet, but the executables are plain files under GAME
    if (CaseInsensitivePaths.find(dir, "GAME\\EMPIRES2.EXE").isPresent()) {
      games.add(new GameDisc(DiscGame.AOK, dir));
    }
    if (CaseInsensitivePaths.find(dir, "GAME\\AGE2_X1\\AGE2_X1.EXE").isPresent()) {
      games.add(new GameDisc(DiscGame.AOC, dir));
    }
    return games;
  }
}
