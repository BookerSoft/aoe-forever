package com.faforever.client.fa;

import java.util.List;

/**
 * AoE Forever: the launcher (talauncher.exe, gpgnet4ta.exe, replayer.exe) is a Windows build only.
 * On Linux and macOS it runs under Wine. The Wine binary is taken from the AOEF_WINE environment
 * variable (for example Tequila's or CrossOver's wine), else "wine" on the PATH. The Wine prefix
 * (bottle) comes from WINEPREFIX as usual.
 */
public final class WineSupport {
  private WineSupport() {
  }

  public static boolean needsWine() {
    return !org.bridj.Platform.isWindows();
  }

  public static String wineBinary() {
    String env = System.getenv("AOEF_WINE");
    return env != null && !env.isBlank() ? env : "wine";
  }

  /** Adds the Wine binary to an empty command list when not on Windows. */
  public static void prefix(List<String> command) {
    if (needsWine()) {
      command.add(wineBinary());
    }
  }
}
