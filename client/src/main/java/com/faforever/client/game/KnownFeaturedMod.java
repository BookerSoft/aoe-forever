package com.faforever.client.game;

import java.util.HashMap;
import java.util.Map;

/**
 * An enumeration of "known" featured mods. They might be added and removed to the server arbitrarily, which is why
 * the client should rely as little as possible on this static definition.
 */
public enum KnownFeaturedMod {
  /** Age of Empires (1997). Technical names match the server's game types (db/aoe-bootstrap.sql). */
  AOE("aoe", "aoe", "EMPIRES.EXE"),
  /** The Rise of Rome expansion: its own exe and DirectPlay app; never plays against AOE. */
  ROR("ror", "ror", "EMPIRESX.EXE"),
  TACC("tacc", "tacc", "TotalA.exe"),
  LADDER_1V1("ladder1v1", "tacc", "TotalA.exe"),
  TAESC("taesc", "taesc", "TotalA.exe"),
  TAZERO("tazero", "tazero", "TotalA.exe"),
  TAMAYHEM("tamayhem", "tamayhem", "TotalA.exe"),
  TAVMOD("tavmod", "tavmod", "TotalA.exe"),
  TATW("tatw", "tatw", "TotalA.exe"),
  COOP("coop", "coop", "TotalA.exe");

  public static final KnownFeaturedMod DEFAULT = ROR;

  private static final Map<String, KnownFeaturedMod> fromString;

  static {
    fromString = new HashMap<>();
    for (KnownFeaturedMod knownFeaturedMod : values()) {
      fromString.put(knownFeaturedMod.technicalName, knownFeaturedMod);
    }
  }

  private final String technicalName;
  private final String baseGameName;
  private final String executableFileName;

  KnownFeaturedMod(String technicalName, String baseGameName, String executableFileName) {
    this.technicalName = technicalName;
    this.baseGameName = baseGameName;
    this.executableFileName = executableFileName;
  }

  public static KnownFeaturedMod fromString(String string) {
    return fromString.get(string);
  }

  public String getTechnicalName() {
    return technicalName;
  }
  public String getBaseGameName() { return baseGameName; }
  public String getExecutableFileName() { return executableFileName; }

  /** True for the Age of Empires games, which need none of Total Annihilation's files. */
  public boolean isAgeOfEmpires() {
    return this == AOE || this == ROR;
  }
}
