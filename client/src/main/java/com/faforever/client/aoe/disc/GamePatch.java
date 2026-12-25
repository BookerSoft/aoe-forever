package com.faforever.client.aoe.disc;

import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.util.Arrays;
import java.util.List;
import java.util.Locale;
import java.util.Properties;

/**
 * A community patch applied after installing from disc: UPatch HD for Rise of Rome, patch 2.1.2 for Age of Empires II
 * (both The Age of Kings and The Conquerors, one run for the shared folder), then UserPatch 1.5 for The Conquerors
 * (it rewrites age2_x1.exe, which also replaces the disc's SafeDisc-protected one). Age of Empires itself gets none.
 * Where they come from is in /aoe/disc/patches.properties.
 *
 * @param id       key in patches.properties
 * @param kind     how its installer runs unattended
 * @param fileName the installer's file name
 * @param sha256   lower-case hex digest of the installer; downloads that do not match are refused
 * @param urls     tried in order; a URL may serve the installer itself or a .zip that contains it
 * @param runEntry when the release file is a zip: the installer's file name inside it; else null
 * @param runSha256 that installer's own SHA-256, so a user's unzipped copy is accepted too; else null
 */
public record GamePatch(String id, String name, Kind kind, String fileName, String sha256, List<String> urls,
                        String runEntry, String runSha256) {

  public enum Kind {
    /** Inno Setup: /SILENT ... /DIR=. */
    INNO,
    /** UserPatch's SetupAoC.exe: copied into the game folder and run there with -i (all v1.5 fixes and features). */
    USERPATCH
  }

  private static final String RESOURCE = "/aoe/disc/patches.properties";

  /** The patches for {@code game}, in the order they are applied. */
  public static List<GamePatch> forGame(DiscGame game) {
    return switch (game) {
      case AOE -> List.of();
      case ROR -> List.of(load("ror"));
      case AOK -> List.of(load("aoe2"));
      case AOC -> List.of(load("aoe2"), load("userpatch"));
    };
  }

  static GamePatch load(String id) {
    Properties properties = new Properties();
    try (InputStream in = GamePatch.class.getResourceAsStream(RESOURCE)) {
      if (in == null) {
        throw new IllegalStateException("Missing resource " + RESOURCE);
      }
      properties.load(in);
    } catch (IOException e) {
      throw new UncheckedIOException(e);
    }
    String name = properties.getProperty(id + ".name");
    if (name == null) {
      throw new IllegalArgumentException("No patch " + id);
    }
    return new GamePatch(id, name,
        Kind.valueOf(properties.getProperty(id + ".kind", "inno").trim().toUpperCase(Locale.ROOT)),
        properties.getProperty(id + ".file"),
        properties.getProperty(id + ".sha256").toLowerCase(Locale.ROOT),
        Arrays.stream(properties.getProperty(id + ".urls", "").trim().split("\\s+")).filter(s -> !s.isBlank())
            .toList(),
        properties.getProperty(id + ".run"),
        java.util.Optional.ofNullable(properties.getProperty(id + ".runSha256")).map(v -> v.toLowerCase(Locale.ROOT))
            .orElse(null));
  }
}
