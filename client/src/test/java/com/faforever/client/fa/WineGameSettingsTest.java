package com.faforever.client.fa;

import com.faforever.client.fa.WineGameSettings.Sync;
import com.faforever.client.game.KnownFeaturedMod;
import org.junit.Rule;
import org.junit.Test;
import org.junit.rules.TemporaryFolder;

import java.nio.file.Path;
import java.util.List;
import java.util.Map;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertTrue;

public class WineGameSettingsTest {

  @Rule
  public TemporaryFolder temp = new TemporaryFolder();

  @Test
  public void defaultsAreLargeAddressAwareAndOtherwiseWinesOwn() {
    WineGameSettings ror = WineGameSettings.defaults(KnownFeaturedMod.ROR);
    assertTrue(ror.largeAddressAware());
    assertEquals("", ror.windowsVersion());
    assertEquals("800x600", ror.desktopSize());
    assertEquals("1024x768", WineGameSettings.defaults(KnownFeaturedMod.AOC).desktopSize());
    assertEquals(Map.of("WINE_LARGE_ADDRESS_AWARE", "1"), ror.environment(true));
  }

  @Test
  public void eachGameIsSavedAndLoadedOnItsOwn() throws Exception {
    Path file = temp.getRoot().toPath().resolve("wine-games.properties");
    WineGameSettings aok = new WineGameSettings(false, "winxp", true, "1280x1024", "gdi", Sync.MSYNC, true, true);
    aok.save(file, KnownFeaturedMod.AOK);
    WineGameSettings aoe = new WineGameSettings(true, "win98", false, "800x600", "", Sync.NONE, false, false);
    aoe.save(file, KnownFeaturedMod.AOE);

    assertEquals(aok, WineGameSettings.load(file, KnownFeaturedMod.AOK));
    assertEquals(aoe, WineGameSettings.load(file, KnownFeaturedMod.AOE));
    assertEquals(WineGameSettings.defaults(KnownFeaturedMod.AOC), WineGameSettings.load(file, KnownFeaturedMod.AOC));
  }

  @Test
  public void environmentFollowsTheSettings() {
    WineGameSettings settings = new WineGameSettings(false, "", false, "", "", Sync.MSYNC, false, true);
    assertEquals(Map.of("WINEMSYNC", "1", "MTL_HUD_ENABLED", "1"), settings.environment(true));
    assertEquals(Map.of("WINEMSYNC", "1"), settings.environment(false));
  }

  @Test
  public void registryCommandsAreKeyedOnTheGamesExe() {
    WineGameSettings settings = new WineGameSettings(true, "winxp", true, "1024x768", "gl", Sync.NONE, true, false);
    List<List<String>> commands = settings.registryCommands(KnownFeaturedMod.AOC);
    String app = "HKCU\\Software\\Wine\\AppDefaults\\age2_x1.exe";
    assertTrue(commands.contains(List.of("add", app, "/v", "Version", "/t", "REG_SZ", "/d", "winxp", "/f")));
    assertTrue(commands.contains(List.of("add", app + "\\Direct3D", "/v", "renderer", "/t", "REG_SZ", "/d", "gl", "/f")));
    assertTrue(commands.contains(List.of("add", "HKCU\\Software\\Wine\\Explorer\\Desktops", "/v", "AoEForever-aoc",
        "/t", "REG_SZ", "/d", "1024x768", "/f")));
    assertTrue(commands.contains(List.of("add", app + "\\Explorer", "/v", "Desktop", "/t", "REG_SZ", "/d", "AoEForever-aoc", "/f")));
    assertTrue(commands.contains(List.of("add", app + "\\Mac Driver", "/v", "CaptureDisplaysForFullscreen", "/t", "REG_SZ", "/d", "y", "/f")));
  }

  @Test
  public void defaultSettingsRemoveTheGamesOverrides() {
    List<List<String>> commands = WineGameSettings.defaults(KnownFeaturedMod.AOE).registryCommands(KnownFeaturedMod.AOE);
    assertFalse(commands.isEmpty());
    for (List<String> command : commands) {
      assertEquals("delete", command.get(0));
      assertTrue(command.get(1).startsWith("HKCU\\Software\\Wine\\AppDefaults\\empires.exe"));
    }
  }
}
