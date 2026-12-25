package com.faforever.client.aoe.disc;

import java.io.IOException;
import java.nio.file.Path;
import java.util.List;
import java.util.Locale;

/** What differs between installing on Windows and into a Wine prefix (macOS, Linux). */
public interface SystemIntegration {

  /** Where a game goes unless the user picks another folder; expansions share their base game's folder. */
  Path defaultInstallDir(DiscGame game);

  /** The path as the game will see it, e.g. {@code C:\Games\Age of Empires}. */
  String windowsPath(Path path) throws IOException;

  /**
   * The disc folder as the game will see it, with a trailing backslash (the setup's CDPath). Under Wine this may map a
   * drive letter of type cdrom to the disc, so the game's CD check finds a CD-ROM drive.
   */
  String discWindowsPath(Path discFolder, RegistryFile registry) throws IOException;

  /** Writes the values; may ask the user for administrator rights (Windows). */
  void importRegistry(RegistryFile registry) throws IOException, InterruptedException;

  /** Installs a TrueType font from the disc for the current user if the system lacks it. */
  void installFont(Path fontFile, RegistryFile registry) throws IOException;

  /**
   * Installs a video codec DLL from the disc into the 32-bit system folder and registers it, as AoE II's setup does
   * for Indeo 5. Returns false when it was left out (Windows blocks Indeo for security).
   */
  boolean installVideoCodec(Path dll, String driverName, RegistryFile registry) throws IOException;

  /**
   * Runs a Windows installer (a game patch's setup) and waits for it; on Windows with administrator rights, as the
   * patches write to the game folder and HKLM. It runs in the installer's folder. Returns its exit code.
   */
  int runInstaller(Path exe, List<String> arguments) throws IOException, InterruptedException;

  /** Things the user still has to do (e.g. enable DirectPlay); empty when nothing is known to be missing. */
  List<String> warnings();

  static SystemIntegration forThisSystem(String wineBinary) {
    String os = System.getProperty("os.name", "").toLowerCase(Locale.ROOT);
    if (os.contains("win")) {
      return new WindowsIntegration();
    }
    return WineIntegration.fromEnvironment(wineBinary);
  }
}
