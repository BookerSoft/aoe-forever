package com.faforever.client.aoe.disc;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.TimeUnit;

/**
 * Windows: HKLM values are imported with {@code reg import /reg:32} from one elevated script, which also turns on the
 * DirectPlay optional feature (the discs' DPLAY50A installer does not run on current Windows). HKCU values and fonts
 * need no elevation.
 */
final class WindowsIntegration implements SystemIntegration {

  private final List<String> warnings = new ArrayList<>();

  @Override
  public Path defaultInstallDir() {
    String drive = System.getenv().getOrDefault("SystemDrive", "C:");
    // not Program Files: the games write savegames and settings into their own folder
    return Paths.get(drive + "\\", "Games", "Age of Empires");
  }

  @Override
  public String windowsPath(Path path) {
    return path.toAbsolutePath().normalize().toString();
  }

  @Override
  public String discWindowsPath(Path discFolder, RegistryFile registry) {
    String path = windowsPath(discFolder);
    return path.endsWith("\\") ? path : path + "\\";
  }

  @Override
  public void importRegistry(RegistryFile registry) throws IOException, InterruptedException {
    Path dir = Files.createTempDirectory("aoef-install");
    RegistryFile user = registry.only(RegistryFile.Hive.HKCU);
    if (!user.isEmpty()) {
      Path userReg = dir.resolve("aoe-user.reg");
      Files.write(userReg, user.renderBytes(false));
      run(List.of("reg.exe", "import", userReg.toString()), "reg import (current user)");
    }

    RegistryFile machine = registry.only(RegistryFile.Hive.HKLM);
    Path machineReg = dir.resolve("aoe-machine.reg");
    Files.write(machineReg, machine.renderBytes(false));
    Path script = dir.resolve("aoe-machine.cmd");
    Files.writeString(script, String.join("\r\n",
        "@echo off",
        "reg.exe import \"%~dp0aoe-machine.reg\" /reg:32",
        "if errorlevel 1 exit /b 1",
        "dism.exe /online /enable-feature /featurename:DirectPlay /all /norestart /quiet",
        "exit /b 0",
        ""), StandardCharsets.US_ASCII);

    String psPath = script.toString().replace("'", "''");
    String command = "$p = Start-Process -FilePath 'cmd.exe' -ArgumentList '/c \"" + psPath + "\"'"
        + " -Verb RunAs -Wait -PassThru -WindowStyle Hidden; exit $p.ExitCode";
    run(List.of("powershell.exe", "-NoProfile", "-NonInteractive", "-Command", command),
        "registering the games (administrator)");
  }

  private static void run(List<String> command, String what) throws IOException, InterruptedException {
    Process process = new ProcessBuilder(command).redirectErrorStream(true).start();
    String output = new String(process.getInputStream().readAllBytes(), StandardCharsets.UTF_8);
    if (!process.waitFor(10, TimeUnit.MINUTES)) {
      process.destroyForcibly();
      throw new IOException(what + " timed out");
    }
    if (process.exitValue() != 0) {
      throw new IOException(what + " failed (exit " + process.exitValue() + "): " + output.strip());
    }
  }

  @Override
  public void installFont(Path fontFile, RegistryFile registry) throws IOException {
    String name = fontFile.getFileName().toString();
    Path systemFonts = Paths.get(System.getenv().getOrDefault("WINDIR", "C:\\Windows"), "Fonts");
    if (CaseInsensitivePaths.find(systemFonts, name).isPresent()) {
      return;
    }
    String localAppData = System.getenv("LOCALAPPDATA");
    if (localAppData == null) {
      return;
    }
    Path userFonts = Paths.get(localAppData, "Microsoft", "Windows", "Fonts");
    Files.createDirectories(userFonts);
    Path target = userFonts.resolve(name);
    Files.copy(fontFile, target, StandardCopyOption.REPLACE_EXISTING);
    target.toFile().setWritable(true);
    String face = name.replaceFirst("(?i)\\.ttf$", "");
    registry.string(RegistryFile.Hive.HKCU, "Software\\Microsoft\\Windows NT\\CurrentVersion\\Fonts",
        face + " (TrueType)", target.toString());
  }

  @Override
  public List<String> warnings() {
    return warnings;
  }
}
