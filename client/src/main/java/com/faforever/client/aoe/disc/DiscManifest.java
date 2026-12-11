package com.faforever.client.aoe.disc;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;

/**
 * The file list a game's CD setup copies: install group, path on the disc (or in its cabinet), path in the install
 * folder. Numeric groups are bit masks of install types (bit 1 = Typical); see the manifests' headers.
 */
public final class DiscManifest {

  public static final String GROUP_TYPICAL = "1";
  /** Pre-game cinematics and spoken help; the setup's "Full" install only. */
  public static final String GROUP_FULL = "2";
  /** Rise of Rome's disc carries the Age of Empires 1.0b update; its setup applies it to the AoE install. */
  public static final String GROUP_PATCH = "patch";
  /** A video codec DLL for the system folder (AoE II's Indeo 5). */
  public static final String GROUP_CODEC = "codec";
  /** A TrueType font the setup installs into Windows. */
  public static final String GROUP_FONT = "font";

  public record Entry(String group, String discPath, String installPath) {
  }

  private final DiscGame game;
  private final List<Entry> entries;

  private DiscManifest(DiscGame game, List<Entry> entries) {
    this.game = game;
    this.entries = List.copyOf(entries);
  }

  public DiscGame getGame() { return game; }
  public List<Entry> getEntries() { return entries; }

  public static DiscManifest load(DiscGame game) {
    String resource = "/aoe/disc/" + game.getManifestResource();
    try (InputStream in = DiscManifest.class.getResourceAsStream(resource)) {
      if (in == null) {
        throw new IllegalStateException("Missing resource " + resource);
      }
      return parse(game, in);
    } catch (IOException e) {
      throw new UncheckedIOException(e);
    }
  }

  static DiscManifest parse(DiscGame game, InputStream in) throws IOException {
    List<Entry> entries = new ArrayList<>();
    BufferedReader reader = new BufferedReader(new InputStreamReader(in, StandardCharsets.UTF_8));
    String line;
    while ((line = reader.readLine()) != null) {
      if (line.isBlank() || line.startsWith("#")) {
        continue;
      }
      String[] parts = line.split("\t");
      if (parts.length != 3) {
        throw new IOException("Bad manifest line: " + line);
      }
      entries.add(new Entry(parts[0], parts[1], parts[2]));
    }
    return new DiscManifest(game, entries);
  }
}
