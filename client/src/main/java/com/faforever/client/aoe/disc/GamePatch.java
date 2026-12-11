package com.faforever.client.aoe.disc;

import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.util.Arrays;
import java.util.List;
import java.util.Locale;
import java.util.Optional;
import java.util.Properties;

/**
 * A community patch applied after installing from disc: UPatch HD for Rise of Rome, patch 2.1.2 for Age of Empires II
 * (both The Age of Kings and The Conquerors, one run for the shared folder). Age of Empires itself gets none. Both are
 * Inno Setup installers; where they come from is in /aoe/disc/patches.properties.
 *
 * @param id       key in patches.properties
 * @param fileName the installer's file name
 * @param sha256   lower-case hex digest of the installer; downloads that do not match are refused
 * @param urls     tried in order; a URL may serve the installer itself or a .zip that contains it
 */
public record GamePatch(String id, String name, String fileName, String sha256, List<String> urls) {

  private static final String RESOURCE = "/aoe/disc/patches.properties";

  /** The patch for {@code game}, if it has one. */
  public static Optional<GamePatch> forGame(DiscGame game) {
    return switch (game) {
      case ROR -> Optional.of(load("ror"));
      case AOK, AOC -> Optional.of(load("aoe2"));
      default -> Optional.empty();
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
    return new GamePatch(id, name, properties.getProperty(id + ".file"),
        properties.getProperty(id + ".sha256").toLowerCase(Locale.ROOT),
        Arrays.stream(properties.getProperty(id + ".urls", "").trim().split("\\s+")).filter(s -> !s.isBlank())
            .toList());
  }
}
