package com.faforever.client.os;

import java.util.Locale;

/**
 * OS detection from the os.name property. Replaces org.bridj.Platform.isXxx(): BridJ 0.7.0 ships no
 * arm64 macOS library and crashes the client on Apple Silicon as soon as its Platform class loads.
 */
public final class OperatingSystem {
  private static final String OS_NAME = System.getProperty("os.name", "").toLowerCase(Locale.ROOT);
  private static final String OS_VERSION = System.getProperty("os.version", "");

  private OperatingSystem() {
  }

  public static boolean isWindows() {
    return OS_NAME.startsWith("windows");
  }

  public static boolean isWindows7() {
    return isWindows() && (OS_NAME.equals("windows 7") || OS_VERSION.startsWith("6.1"));
  }

  public static boolean isMacOSX() {
    return OS_NAME.startsWith("mac") || OS_NAME.startsWith("darwin");
  }

  public static boolean isLinux() {
    return OS_NAME.startsWith("linux");
  }
}
