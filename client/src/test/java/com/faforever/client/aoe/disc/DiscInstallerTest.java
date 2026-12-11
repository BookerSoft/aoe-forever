package com.faforever.client.aoe.disc;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

public class DiscInstallerTest {

  @TempDir
  Path temp;

  /** Records what would be written instead of touching a real registry. */
  static class FakeSystem implements SystemIntegration {
    final List<RegistryFile> imported = new ArrayList<>();
    final List<Path> codecs = new ArrayList<>();
    final List<Path> fonts = new ArrayList<>();
    final List<List<String>> installers = new ArrayList<>();

    @Override
    public Path defaultInstallDir(DiscGame game) {
      return null;
    }

    @Override
    public boolean installVideoCodec(Path dll, String driverName, RegistryFile registry) {
      codecs.add(dll);
      registry.string(RegistryFile.Hive.HKLM, "Software\\Microsoft\\Windows NT\\CurrentVersion\\Drivers32", driverName,
          dll.getFileName().toString());
      return true;
    }

    @Override
    public int runInstaller(Path exe, List<String> arguments) {
      List<String> command = new ArrayList<>(List.of(exe.toString()));
      command.addAll(arguments);
      installers.add(command);
      return 0;
    }

    @Override
    public String windowsPath(Path path) {
      return "C:\\Games\\Age of Empires";
    }

    @Override
    public String discWindowsPath(Path discFolder, RegistryFile registry) {
      return "D:\\";
    }

    @Override
    public void importRegistry(RegistryFile registry) {
      imported.add(registry);
    }

    @Override
    public void installFont(Path fontFile, RegistryFile registry) {
      fonts.add(fontFile);
    }

    @Override
    public List<String> warnings() {
      return List.of();
    }
  }

  /** A disc tree with every manifest file as a few bytes; disc names in the given case. */
  static Path fakeDisc(Path root, DiscGame game, boolean lowerCase, String setupName) throws IOException {
    Files.createDirectories(root);
    Files.writeString(root.resolve(setupName), "setup");
    for (DiscManifest.Entry entry : DiscManifest.load(game).getEntries()) {
      String path = entry.discPath().replace('\\', '/');
      if (lowerCase) {
        path = path.toLowerCase(Locale.ROOT);
      }
      Path file = root.resolve(path);
      Files.createDirectories(file.getParent());
      Files.writeString(file, entry.discPath(), StandardCharsets.UTF_8);
    }
    return root;
  }

  @Test
  public void manifestsMatchTheDecodedSetupScripts() {
    DiscManifest aoe = DiscManifest.load(DiscGame.AOE);
    DiscManifest ror = DiscManifest.load(DiscGame.ROR);
    assertEquals(235, aoe.getEntries().size());
    assertTrue(aoe.getEntries().contains(new DiscManifest.Entry("1", "GAME\\DATA\\AGGRES_1.PER",
        "Data\\aggressive 3 attackers.per")));
    assertTrue(ror.getEntries().contains(new DiscManifest.Entry("1", "game\\LANGUA_1.DLL", "languagex.dll")));
    assertTrue(ror.getEntries().stream().noneMatch(e -> e.installPath().contains("%")));
    assertTrue(aoe.getEntries().stream().noneMatch(e -> e.installPath().contains("%")));
  }

  @Test
  public void findsBothGamesOnACompilationDiscInASubfolder() throws IOException {
    Path volume = temp.resolve("Volumes/AOE_GOLD");
    fakeDisc(volume.resolve("aoe1ror/uk"), DiscGame.AOE, true, "aoesetup.exe");
    fakeDisc(volume.resolve("aoe1ror/uk"), DiscGame.ROR, true, "setupexp.dll");

    List<GameDisc> discs = DiscLocator.findDiscs(List.of(volume));

    assertEquals(List.of(new GameDisc(DiscGame.AOE, volume.resolve("aoe1ror/uk")),
        new GameDisc(DiscGame.ROR, volume.resolve("aoe1ror/uk"))), discs);
  }

  @Test
  public void installsAoeThenRorWithLongNamesAndRegistry() throws Exception {
    Path aoeDisc = fakeDisc(temp.resolve("aoe"), DiscGame.AOE, false, "AOESETUP.EXE");
    Path rorDisc = fakeDisc(temp.resolve("ror"), DiscGame.ROR, true, "AOESETUP.EXE");
    Path install = temp.resolve("install");
    FakeSystem system = new FakeSystem();

    DiscInstaller.Report report = new DiscInstaller(system).install(
        List.of(new GameDisc(DiscGame.ROR, rorDisc), new GameDisc(DiscGame.AOE, aoeDisc)),
        new DiscInstaller.Options(install, true, false), (f, d, t) -> {}, () -> false);

    assertTrue(Files.isRegularFile(install.resolve("Empires.exe")));
    assertTrue(Files.isRegularFile(install.resolve("EMPIRESX.EXE")));
    assertTrue(Files.isRegularFile(install.resolve("Data/aggressive 3 attackers.per")));
    assertTrue(Files.isRegularFile(install.resolve("Campaign/EXPANSION 1 RISE OF ROME.CPX")));
    assertTrue(CaseInsensitivePaths.find(install, "data2\\BlkEdge.Dat").isPresent());
    try (var top = Files.list(install)) { // one folder per name, whatever case the scripts use
      assertEquals(1, top.filter(p -> p.getFileName().toString().equalsIgnoreCase("data2")).count());
    }
    assertTrue(Files.isRegularFile(install.resolve("Avi/INTRO.AVI")));
    assertTrue(CaseInsensitivePaths.find(install, "savegame").filter(Files::isDirectory).isPresent());
    // RoR's disc carries the AoE 1.0b update; installed together, it is applied like the original setup does
    assertEquals("patch\\empires.exe", Files.readString(install.resolve("Empires.exe")));
    assertTrue(Files.isWritable(install.resolve("Empires.exe")));
    assertTrue(report.missingOptionalFiles().isEmpty());
    assertEquals(install.resolve("EMPIRESX.EXE"), report.executables().get(DiscGame.ROR));

    String reg = system.imported.get(0).render(true);
    assertTrue(reg.contains("[HKEY_LOCAL_MACHINE\\SOFTWARE\\Wow6432Node\\Microsoft\\DirectPlay\\Applications\\Age of Empires Expansion]"));
    assertTrue(reg.contains("\"Guid\"=\"{8701C5C1-337B-11d2-839B-00609707F508}\""));
    assertTrue(reg.contains("\"Guid\"=\"{3422E982-1A89-11d1-B093-00A024C74776}\""));
    assertTrue(reg.contains("\"CDPath\"=\"D:\\\\\""));
    assertTrue(reg.contains("\"Version\"=\"1.0b\""));
    assertFalse(reg.contains("\"Version\"=\"1.0a\""));
    assertTrue(reg.contains("\"LangID\"=dword:00000009"));
    assertTrue(reg.contains("[HKEY_CURRENT_USER\\SOFTWARE\\Microsoft\\Games\\Age of Empires]"));
  }

  @Test
  public void typicalInstallSkipsCinematics() throws Exception {
    Path aoeDisc = fakeDisc(temp.resolve("aoe"), DiscGame.AOE, false, "AOESETUP.EXE");
    Path install = temp.resolve("install");
    new DiscInstaller(new FakeSystem()).install(List.of(new GameDisc(DiscGame.AOE, aoeDisc)),
        new DiscInstaller.Options(install, false, false), (f, d, t) -> {}, () -> false);
    assertTrue(Files.isRegularFile(install.resolve("Empires.exe")));
    assertFalse(Files.exists(install.resolve("Avi/INTRO.AVI")));
  }

  @Test
  public void rorAloneDoesNotReplaceAnExistingAoeExe() throws Exception {
    Path rorDisc = fakeDisc(temp.resolve("ror"), DiscGame.ROR, false, "AOESETUP.EXE");
    Path install = Files.createDirectories(temp.resolve("install"));
    Files.writeString(install.resolve("Empires.exe"), "upatch");
    new DiscInstaller(new FakeSystem()).install(List.of(new GameDisc(DiscGame.ROR, rorDisc)),
        new DiscInstaller.Options(install, false, false), (f, d, t) -> {}, () -> false);
    assertEquals("upatch", Files.readString(install.resolve("Empires.exe")));
    assertTrue(Files.isRegularFile(install.resolve("EMPIRESX.EXE")));
  }

  @Test
  public void rorNeedsAoe() throws Exception {
    Path rorDisc = fakeDisc(temp.resolve("ror"), DiscGame.ROR, false, "AOESETUP.EXE");
    assertThrows(DiscInstallException.class, () -> new DiscInstaller(new FakeSystem()).install(
        List.of(new GameDisc(DiscGame.ROR, rorDisc)),
        new DiscInstaller.Options(temp.resolve("empty"), false, false), (f, d, t) -> {}, () -> false));
  }

  @Test
  public void incompleteDiscIsRefusedBeforeCopying() throws Exception {
    Path aoeDisc = fakeDisc(temp.resolve("aoe"), DiscGame.AOE, false, "AOESETUP.EXE");
    Files.delete(aoeDisc.resolve("GAME/DATA/GRAPHICS.DRS"));
    Path install = temp.resolve("install");
    DiscInstallException e = assertThrows(DiscInstallException.class, () -> new DiscInstaller(new FakeSystem())
        .install(List.of(new GameDisc(DiscGame.AOE, aoeDisc)), new DiscInstaller.Options(install, false, false),
            (f, d, t) -> {}, () -> false));
    assertTrue(e.getMessage().contains("GRAPHICS.DRS"));
    assertFalse(Files.exists(install.resolve("Empires.exe")));
  }

  @Test
  public void winePathsUseTheBottlesDriveLetters() throws IOException {
    Path prefix = temp.resolve("bottle");
    Path dosdevices = Files.createDirectories(prefix.resolve("dosdevices"));
    Path driveC = Files.createDirectories(prefix.resolve("drive_c/Program Files (x86)"));
    Files.createSymbolicLink(dosdevices.resolve("c:"), Path.of("../drive_c"));
    Path cd = Files.createDirectories(temp.resolve("Volumes/AOE/aoe1ror/uk"));
    WineIntegration wine = new WineIntegration(prefix, "wine");

    assertEquals("C:\\Program Files (x86)\\Microsoft Games\\Age of Empires",
        wine.windowsPath(wine.defaultInstallDir(DiscGame.ROR)));
    assertEquals("C:\\Program Files (x86)\\Microsoft Games\\Age of Empires II",
        wine.windowsPath(wine.defaultInstallDir(DiscGame.AOC)));

    // the disc folder is on the same file system as the temp dir here, so it falls back to Z:
    RegistryFile registry = new RegistryFile();
    assertTrue(wine.discWindowsPath(cd, registry).startsWith("Z:\\"));

    Files.createSymbolicLink(dosdevices.resolve("d:"), temp.resolve("Volumes/AOE"));
    assertEquals("D:\\aoe1ror\\uk", wine.windowsPath(cd));
  }

  @Test
  public void registryRendersThe32BitView() {
    RegistryFile registry = new RegistryFile()
        .string(RegistryFile.Hive.HKLM, "SOFTWARE\\Microsoft\\DirectPlay\\Applications\\Age of Empires", "Path",
            "C:\\A \"q\"")
        .unredirectedString(RegistryFile.Hive.HKLM, "Software\\Wine\\Drives", "d:", "cdrom");
    String plain = registry.render(false);
    String wow = registry.render(true);
    assertTrue(plain.startsWith("Windows Registry Editor Version 5.00"));
    assertTrue(plain.contains("[HKEY_LOCAL_MACHINE\\SOFTWARE\\Microsoft\\DirectPlay\\Applications\\Age of Empires]"));
    assertTrue(plain.contains("\"Path\"=\"C:\\\\A \\\"q\\\"\""));
    assertTrue(wow.contains("[HKEY_LOCAL_MACHINE\\SOFTWARE\\Wow6432Node\\Microsoft\\DirectPlay"));
    assertTrue(wow.contains("[HKEY_LOCAL_MACHINE\\Software\\Wine\\Drives]"));
    byte[] bytes = registry.renderBytes(true);
    assertEquals((byte) 0xFF, bytes[0]);
    assertEquals((byte) 0xFE, bytes[1]);
  }
}
