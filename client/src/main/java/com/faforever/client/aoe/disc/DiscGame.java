package com.faforever.client.aoe.disc;

/**
 * The two original games whose CD setup we replicate. Values come from AOESETUP.EXE (AoE) and the Rise of Rome
 * setup engine's SETUPDATA script, decoded statically; see docs/CD-INSTALL.md.
 */
public enum DiscGame {
  AOE("aoe", "Age of Empires", "Empires.exe", "aoe.manifest",
      "Age of Empires", "{3422E982-1A89-11d1-B093-00A024C74776}", "Empires.Exe"),
  ROR("ror", "Age of Empires: The Rise of Rome", "EMPIRESX.EXE", "ror.manifest",
      "Age of Empires Expansion", "{8701C5C1-337B-11d2-839B-00609707F508}", "EmpiresX.Exe");

  /** Featured mod technical name and launcher --gamemod (lower case). */
  private final String technicalName;
  private final String displayName;
  /** Executable name in the install folder, as the setup writes it. */
  private final String exeName;
  private final String manifestResource;
  /** Key name under HKLM\SOFTWARE\Microsoft\DirectPlay\Applications. */
  private final String directPlayName;
  private final String directPlayGuid;
  /** The "File" value the setup registers with DirectPlay. */
  private final String directPlayFile;

  DiscGame(String technicalName, String displayName, String exeName, String manifestResource,
           String directPlayName, String directPlayGuid, String directPlayFile) {
    this.technicalName = technicalName;
    this.displayName = displayName;
    this.exeName = exeName;
    this.manifestResource = manifestResource;
    this.directPlayName = directPlayName;
    this.directPlayGuid = directPlayGuid;
    this.directPlayFile = directPlayFile;
  }

  public String getTechnicalName() { return technicalName; }
  public String getDisplayName() { return displayName; }
  public String getExeName() { return exeName; }
  String getManifestResource() { return manifestResource; }
  public String getDirectPlayName() { return directPlayName; }
  public String getDirectPlayGuid() { return directPlayGuid; }
  public String getDirectPlayFile() { return directPlayFile; }

  public static java.util.Optional<DiscGame> fromTechnicalName(String name) {
    for (DiscGame game : values()) {
      if (game.technicalName.equalsIgnoreCase(name)) {
        return java.util.Optional.of(game);
      }
    }
    return java.util.Optional.empty();
  }
}
