package com.faforever.client.aoe.disc;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

/** Age of Empires II discs: most files come out of a cabinet. */
public class Aoe2DiscInstallTest {

  @TempDir
  Path temp;

  /**
   * A disc like the real ones: GAME\ files plain on the disc, codec and fonts in the root, everything else in the
   * cabinet (MSZIP, as the test writer makes it).
   */
  static Path fakeDisc(Path root, DiscGame game, String cabinet) throws IOException {
    Map<String, byte[]> cabFiles = new LinkedHashMap<>();
    for (DiscManifest.Entry entry : DiscManifest.load(game).getEntries()) {
      byte[] content = entry.discPath().getBytes(StandardCharsets.UTF_8);
      boolean plain = entry.discPath().regionMatches(true, 0, "game\\", 0, 5)
          || entry.group().equals("codec") || entry.group().equals("font");
      if (plain) {
        Path file = root.resolve(entry.discPath().replace('\\', '/'));
        Files.createDirectories(file.getParent());
        Files.write(file, content);
      } else {
        cabFiles.put(entry.discPath(), content);
      }
    }
    Path cab = root.resolve(cabinet);
    Files.createDirectories(cab.getParent());
    Files.write(cab, TestCabWriter.write(cabFiles, TestCabWriter.MSZIP));
    return root;
  }

  @Test
  public void manifestsHaveTheExpectedShape() {
    DiscManifest aok = DiscManifest.load(DiscGame.AOK);
    DiscManifest aoc = DiscManifest.load(DiscGame.AOC);
    assertEquals(806, aok.getEntries().size());
    assertEquals(590, aoc.getEntries().size());
    assertTrue(aok.getEntries().contains(new DiscManifest.Entry("codec", "System\\Indeo\\ir50_32.dll", "ir50_32.dll")));
    assertTrue(aoc.getEntries().contains(
        new DiscManifest.Entry("1", "game\\AGE2_X1\\AGE2_X1.EXE", "age2_x1\\age2_x1.exe")));
    assertTrue(aok.getEntries().stream().noneMatch(e -> e.installPath().contains("%")));
    assertTrue(aoc.getEntries().stream().noneMatch(e -> e.installPath().contains("%")));
  }

  @Test
  public void installGroupsAreBitMasks() {
    assertTrue(DiscInstaller.wanted("1", false, false));
    assertTrue(DiscInstaller.wanted("3", false, false));
    assertFalse(DiscInstaller.wanted("4", false, false));
    assertFalse(DiscInstaller.wanted("2", false, false));
    assertTrue(DiscInstaller.wanted("4", true, false));
    assertFalse(DiscInstaller.wanted("patch", true, false));
  }

  @Test
  public void findsBothDiscs() throws IOException {
    Path aok = fakeDisc(temp.resolve("Volumes/AOE2"), DiscGame.AOK, "game/Empires2.Cab");
    Path aoc = fakeDisc(temp.resolve("Volumes/AOC"), DiscGame.AOC, "MSGAME.CAB");
    assertEquals(List.of(new GameDisc(DiscGame.AOK, aok), new GameDisc(DiscGame.AOC, aoc)),
        DiscLocator.findDiscs(List.of(temp.resolve("Volumes"))));
  }

  @Test
  public void installsAgeOfKingsAndConquerorsFromTheirCabinets() throws Exception {
    Path aokDisc = fakeDisc(temp.resolve("aok"), DiscGame.AOK, "game/Empires2.Cab");
    Path aocDisc = fakeDisc(temp.resolve("aoc"), DiscGame.AOC, "MSGAME.CAB");
    Path install = temp.resolve("Age of Empires II");
    DiscInstallerTest.FakeSystem system = new DiscInstallerTest.FakeSystem();
    long[] last = {0, 0};

    DiscInstaller.Report report = new DiscInstaller(system).install(
        List.of(new GameDisc(DiscGame.AOC, aocDisc), new GameDisc(DiscGame.AOK, aokDisc)),
        new DiscInstaller.Options(install, false, false), (f, done, total) -> {
          last[0] = done;
          last[1] = total;
        }, () -> false);

    // from the AoK cabinet, from the GAME folder, and the Conquerors' renamed files; the Conquerors replace some
    assertEquals("DATA\\sounds.drs", Files.readString(CaseInsensitivePaths.find(install, "DATA\\sounds.drs")
        .orElseThrow()));
    assertEquals("Data\\graphics.drs", Files.readString(CaseInsensitivePaths.find(install, "DATA\\graphics.drs")
        .orElseThrow()));
    assertEquals("game\\EMPIRES2.EXE", Files.readString(install.resolve("EMPIRES2.EXE")));
    assertEquals("game\\AGE2_X1\\AGE2_X1.EXE", Files.readString(
        CaseInsensitivePaths.find(install, "age2_x1\\age2_x1.exe").orElseThrow()));
    assertTrue(CaseInsensitivePaths.find(install, "Data\\empires2_x1.dat").isPresent());
    assertTrue(CaseInsensitivePaths.find(install, "language_x1.dll").isPresent());
    // Typical: no Full-only videos or music
    assertTrue(CaseInsensitivePaths.find(install, "AVI\\AGE2.AVI").isEmpty());
    assertTrue(CaseInsensitivePaths.find(install, "SaveGame").filter(Files::isDirectory).isPresent());
    try (var top = Files.list(install)) {
      assertEquals(1, top.filter(p -> p.getFileName().toString().equalsIgnoreCase("data")).count());
    }
    try (var leftovers = Files.walk(install)) {
      assertTrue(leftovers.noneMatch(p -> p.toString().endsWith(".aoef-part")));
    }
    assertEquals(last[1], last[0]);

    assertEquals(install.resolve("EMPIRES2.EXE"), report.executables().get(DiscGame.AOK));
    assertEquals(List.of(aokDisc.resolve("System/Indeo/ir50_32.dll")), system.codecs);
    assertEquals(19, system.fonts.size());

    String reg = system.imported.get(0).render(true);
    assertTrue(reg.contains("[HKEY_LOCAL_MACHINE\\SOFTWARE\\Wow6432Node\\Microsoft\\Microsoft Games\\Age of Empires\\2.0]"));
    assertTrue(reg.contains("[HKEY_LOCAL_MACHINE\\SOFTWARE\\Wow6432Node\\Microsoft\\DirectPlay\\Applications\\"
        + "Age of Empires II - The Conquerors Expansion]"));
    assertTrue(reg.contains("\"Guid\"=\"{FB69A260-5031-11d3-A2D4-006097BA6550}\""));
    assertTrue(reg.contains("\"Guid\"=\"{5DE93F3F-FC90-4ee1-AE5A-63DAFA055950}\""));
    assertTrue(reg.contains("\"Launcher\"=\"\\\\age2_x1.Exe\""));
    assertTrue(reg.contains("\"Path\"=\"C:\\\\Games\\\\Age of Empires\\\\Age2_X1\""));
    assertTrue(reg.contains("\"VIDC.IV50\"=\"ir50_32.dll\""));
    assertTrue(reg.contains("\"InstalledGroup\"=\"1\""));
  }

  @Test
  public void fullInstallTakesEveryGroup() throws Exception {
    Path aokDisc = fakeDisc(temp.resolve("aok"), DiscGame.AOK, "game/Empires2.Cab");
    Path install = temp.resolve("install");
    new DiscInstaller(new DiscInstallerTest.FakeSystem()).install(List.of(new GameDisc(DiscGame.AOK, aokDisc)),
        new DiscInstaller.Options(install, true, false), (f, d, t) -> { }, () -> false);
    assertTrue(Files.isRegularFile(install.resolve("AVI/AGE2.AVI")));
  }

  @Test
  public void conquerorsNeedsAgeOfKings() throws Exception {
    Path aocDisc = fakeDisc(temp.resolve("aoc"), DiscGame.AOC, "MSGAME.CAB");
    DiscInstallException e = assertThrows(DiscInstallException.class, () -> new DiscInstaller(
        new DiscInstallerTest.FakeSystem()).install(List.of(new GameDisc(DiscGame.AOC, aocDisc)),
        new DiscInstaller.Options(temp.resolve("empty"), false, false), (f, d, t) -> { }, () -> false));
    assertTrue(e.getMessage().contains("Age of Kings"));
  }

  @Test
  public void missingCabinetIsRefused() throws Exception {
    Path aokDisc = fakeDisc(temp.resolve("aok"), DiscGame.AOK, "game/Empires2.Cab");
    Files.delete(aokDisc.resolve("game/Empires2.Cab"));
    DiscInstallException e = assertThrows(DiscInstallException.class, () -> new DiscInstaller(
        new DiscInstallerTest.FakeSystem()).install(List.of(new GameDisc(DiscGame.AOK, aokDisc)),
        new DiscInstaller.Options(temp.resolve("install"), false, false), (f, d, t) -> { }, () -> false));
    assertTrue(e.getMessage().contains("graphics.drs"));
    assertFalse(Files.exists(temp.resolve("install/EMPIRES2.EXE")));
  }

  @Test
  public void familiesAreNotMixed() throws Exception {
    Path aokDisc = fakeDisc(temp.resolve("aok"), DiscGame.AOK, "game/Empires2.Cab");
    Path aoeDisc = DiscInstallerTest.fakeDisc(temp.resolve("aoe"), DiscGame.AOE, false, "AOESETUP.EXE");
    assertThrows(DiscInstallException.class, () -> new DiscInstaller(new DiscInstallerTest.FakeSystem()).install(
        List.of(new GameDisc(DiscGame.AOK, aokDisc), new GameDisc(DiscGame.AOE, aoeDisc)),
        new DiscInstaller.Options(temp.resolve("install"), false, false), (f, d, t) -> { }, () -> false));
  }
}
