package com.faforever.client.aoe.disc;

import java.util.Optional;

/**
 * The original games whose CD setup we replicate. Values come from the setups' scripts (AOESETUP.EXE for Age of
 * Empires; the setup engine's SETUPDATA script for the others), decoded statically, and were checked against real
 * installs; see docs/CD-INSTALL.md.
 */
public enum DiscGame {
  AOE("aoe", "Age of Empires", "Empires.exe", "aoe.manifest", null, "Age of Empires",
      "Age of Empires", "{3422E982-1A89-11d1-B093-00A024C74776}", "Empires.Exe", null),
  ROR("ror", "Age of Empires: The Rise of Rome", "EMPIRESX.EXE", "ror.manifest", AOE, "Age of Empires",
      "Age of Empires Expansion", "{8701C5C1-337B-11d2-839B-00609707F508}", "EmpiresX.Exe", null),
  AOK("aok", "Age of Empires II: The Age of Kings", "EMPIRES2.EXE", "aok.manifest", null, "Age of Empires II",
      "Age of Empires II", "{FB69A260-5031-11d3-A2D4-006097BA6550}", "Empires2.ICD", "Empires2.Exe"),
  AOC("aoc", "Age of Empires II: The Conquerors", "age2_x1\\age2_x1.exe", "aoc.manifest", AOK, "Age of Empires II",
      "Age of Empires II - The Conquerors Expansion", "{5DE93F3F-FC90-4ee1-AE5A-63DAFA055950}", "\\age2_x1.icd",
      "\\age2_x1.Exe");

  /** Featured mod technical name and launcher --gamemod (lower case). */
  private final String technicalName;
  private final String displayName;
  /** Executable path in the install folder, as the setup writes it. */
  private final String exeName;
  private final String manifestResource;
  /** The game an expansion installs into, or null. */
  private final DiscGame baseGame;
  /** Folder name the setups suggest, under Program Files\Microsoft Games. */
  private final String folderName;
  /** Key name under HKLM\SOFTWARE\Microsoft\DirectPlay\Applications. */
  private final String directPlayName;
  private final String directPlayGuid;
  /** The "File" value the setup registers with DirectPlay. */
  private final String directPlayFile;
  /** The "Launcher" value, for games whose File is a SafeDisc loader (.ICD); null when the setup writes none. */
  private final String directPlayLauncher;

  DiscGame(String technicalName, String displayName, String exeName, String manifestResource, DiscGame baseGame,
           String folderName, String directPlayName, String directPlayGuid, String directPlayFile,
           String directPlayLauncher) {
    this.technicalName = technicalName;
    this.displayName = displayName;
    this.exeName = exeName;
    this.manifestResource = manifestResource;
    this.baseGame = baseGame;
    this.folderName = folderName;
    this.directPlayName = directPlayName;
    this.directPlayGuid = directPlayGuid;
    this.directPlayFile = directPlayFile;
    this.directPlayLauncher = directPlayLauncher;
  }

  public String getTechnicalName() { return technicalName; }
  public String getDisplayName() { return displayName; }
  public String getExeName() { return exeName; }
  String getManifestResource() { return manifestResource; }
  public Optional<DiscGame> getBaseGame() { return Optional.ofNullable(baseGame); }
  public String getFolderName() { return folderName; }
  public String getDirectPlayName() { return directPlayName; }
  public String getDirectPlayGuid() { return directPlayGuid; }
  public String getDirectPlayFile() { return directPlayFile; }
  public Optional<String> getDirectPlayLauncher() { return Optional.ofNullable(directPlayLauncher); }

  /** The base game of this game's family (itself for a base game). */
  public DiscGame getFamily() {
    return baseGame == null ? this : baseGame;
  }

  public boolean isAgeOfEmpiresII() {
    return getFamily() == AOK;
  }

  public static Optional<DiscGame> fromTechnicalName(String name) {
    for (DiscGame game : values()) {
      if (game.technicalName.equalsIgnoreCase(name)) {
        return Optional.of(game);
      }
    }
    return Optional.empty();
  }
}
