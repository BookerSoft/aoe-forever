package com.faforever.client.aoe.disc;

import com.sun.net.httpserver.HttpServer;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

import java.io.IOException;
import java.io.OutputStream;
import java.net.InetSocketAddress;
import java.net.http.HttpClient;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.zip.ZipEntry;
import java.util.zip.ZipOutputStream;

import static org.junit.jupiter.api.Assertions.assertArrayEquals;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

public class PatchInstallerTest {

  private static final byte[] SETUP = "MZ pretend Inno Setup".getBytes(StandardCharsets.US_ASCII);

  @TempDir
  Path temp;
  private HttpServer server;

  @AfterEach
  void stop() {
    if (server != null) {
      server.stop(0);
    }
  }

  private GamePatch patch(List<String> urls) throws IOException {
    Path file = Files.write(temp.resolve("ref.exe"), SETUP);
    return new GamePatch("t", "Test patch", GamePatch.Kind.INNO, "TestPatch.exe", PatchInstaller.sha256(file), urls,
        null, null);
  }

  private static byte[] zip(String name, byte[] content) throws IOException {
    var bytes = new java.io.ByteArrayOutputStream();
    try (ZipOutputStream zip = new ZipOutputStream(bytes)) {
      zip.putNextEntry(new ZipEntry("readme.txt"));
      zip.write("hi".getBytes(StandardCharsets.US_ASCII));
      zip.putNextEntry(new ZipEntry(name));
      zip.write(content);
    }
    return bytes.toByteArray();
  }

  private String serve(String path, int status, byte[] body) throws IOException {
    if (server == null) {
      server = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
      server.start();
    }
    server.createContext(path, exchange -> {
      exchange.sendResponseHeaders(status, body.length == 0 ? -1 : body.length);
      try (OutputStream out = exchange.getResponseBody()) {
        out.write(body);
      }
    });
    return "http://127.0.0.1:" + server.getAddress().getPort() + path;
  }

  @Test
  public void patchesGoToTheirOwnGameOnly() {
    assertEquals(List.of(), GamePatch.forGame(DiscGame.AOE));
    assertEquals(List.of("UPatch-HD-1.2-R4-Setup.exe"),
        GamePatch.forGame(DiscGame.ROR).stream().map(GamePatch::fileName).toList());
    GamePatch aoe2 = GamePatch.forGame(DiscGame.AOK).get(0);
    assertEquals(List.of(aoe2), GamePatch.forGame(DiscGame.AOK));
    // the Conquerors: 2.1.2 first, then UserPatch, which rewrites age2_x1.exe
    List<GamePatch> aoc = GamePatch.forGame(DiscGame.AOC);
    assertEquals(aoe2, aoc.get(0));
    assertEquals(GamePatch.Kind.USERPATCH, aoc.get(1).kind());
    assertEquals("UserPatch-1.5.zip", aoc.get(1).fileName());
    assertEquals("2305db208b7e32ea1265e4bc8b2278ea70e5f00ed629aa0b0873f73f64526e5a", aoc.get(1).sha256());
    assertEquals("SetupAoC.exe", aoc.get(1).runEntry());
    assertEquals("84af1435d3a6379192d2ae4c2e6c7d89e721be754a09b6b6c30d59390c4f8d37", aoc.get(1).runSha256());
    assertEquals(GamePatch.Kind.INNO, aoe2.kind());
    assertEquals("849d60e16ccc1dbb0624d1462d3e770b45562a0bb91d517edffe6e8ef0d307af", aoe2.sha256());
    assertTrue(aoe2.urls().get(0).startsWith("https://github.com/BookerSoft/aoe-forever/releases/download/"));
    assertEquals(2, aoe2.urls().size());
  }

  @Test
  public void downloadFallsBackToTheNextUrlAndUnzips() throws Exception {
    String expired = serve("/expired", 403, new byte[0]);
    String wrong = serve("/wrong", 200, "something else".getBytes(StandardCharsets.US_ASCII));
    String zipped = serve("/patch.zip", 200, zip("Setup/TestPatch.exe", SETUP));
    GamePatch patch = patch(List.of(expired, wrong, zipped));
    PatchInstaller installer = new PatchInstaller(new DiscInstallerTest.FakeSystem(), HttpClient.newHttpClient(),
        temp.resolve("cache"));

    Path setup = installer.download(patch, (d, t) -> { }, () -> false);

    assertArrayEquals(SETUP, Files.readAllBytes(setup));
    assertEquals(temp.resolve("cache/TestPatch.exe"), setup);
    // cached: no server needed the second time
    assertEquals(setup, new PatchInstaller(new DiscInstallerTest.FakeSystem(), HttpClient.newHttpClient(),
        temp.resolve("cache")).download(patch(List.of()), (d, t) -> { }, () -> false));
  }

  @Test
  public void downloadFailureNamesEachSource() throws Exception {
    GamePatch patch = patch(List.of(serve("/gone", 404, new byte[0])));
    PatchInstaller installer = new PatchInstaller(new DiscInstallerTest.FakeSystem(), HttpClient.newHttpClient(),
        temp.resolve("cache"));
    IOException e = assertThrows(IOException.class, () -> installer.download(patch, (d, t) -> { }, () -> false));
    assertTrue(e.getMessage().contains("HTTP 404"), e.getMessage());
  }

  @Test
  public void userFileMustBeThePatch() throws Exception {
    GamePatch patch = patch(List.of());
    PatchInstaller installer = new PatchInstaller(new DiscInstallerTest.FakeSystem(), HttpClient.newHttpClient(),
        temp.resolve("cache"));
    Path other = Files.writeString(temp.resolve("other.exe"), "not it");
    assertThrows(IOException.class, () -> installer.fromFile(patch, other));
    Path zip = Files.write(temp.resolve("dl.zip"), zip("TestPatch.exe", SETUP));
    assertArrayEquals(SETUP, Files.readAllBytes(installer.fromFile(patch, zip)));
  }

  @Test
  public void appliesSilentlyIntoTheGameFolder() throws Exception {
    DiscInstallerTest.FakeSystem system = new DiscInstallerTest.FakeSystem();
    Path setup = Files.write(temp.resolve("TestPatch.exe"), SETUP);
    new PatchInstaller(system, temp.resolve("cache")).apply(patch(List.of()), setup, temp.resolve("game"));
    assertEquals(List.of(setup.toString(), "/SILENT", "/SUPPRESSMSGBOXES", "/NORESTART", "/SP-",
        "/DIR=C:\\Games\\Age of Empires"), system.installers.get(0));

  }

  /** UserPatch ships as a zip: SetupAoC.exe is unpacked, copied into the game folder, run there and removed. */
  @Test
  public void userPatchZipRunsSetupAocFromTheGameFolder() throws Exception {
    byte[] setupAoc = "MZ pretend SetupAoC".getBytes(StandardCharsets.US_ASCII);
    Path exeRef = Files.write(temp.resolve("SetupAoC.ref"), setupAoc);
    Path zip = temp.resolve("UserPatch-1.5.zip");
    try (ZipOutputStream out = new ZipOutputStream(Files.newOutputStream(zip))) {
      out.putNextEntry(new ZipEntry("__MACOSX/UserPatch/._SetupAoC.exe"));
      out.write(new byte[]{0, 5, 22, 7});
      out.putNextEntry(new ZipEntry("UserPatch/Readme.html"));
      out.write("readme".getBytes(StandardCharsets.US_ASCII));
      out.putNextEntry(new ZipEntry("UserPatch/SetupAoC.exe"));
      out.write(setupAoc);
    }
    GamePatch patch = new GamePatch("userpatch", "UserPatch 1.5", GamePatch.Kind.USERPATCH, "UserPatch-1.5.zip",
        PatchInstaller.sha256(zip), List.of(serve("/UserPatch-1.5.zip", 200, Files.readAllBytes(zip))),
        "SetupAoC.exe", PatchInstaller.sha256(exeRef));
    DiscInstallerTest.FakeSystem system = new DiscInstallerTest.FakeSystem();
    PatchInstaller installer = new PatchInstaller(system, HttpClient.newHttpClient(), temp.resolve("cache"));

    Path downloaded = installer.download(patch, (d, t) -> { }, () -> false);
    assertEquals(temp.resolve("cache/UserPatch-1.5.zip"), downloaded);
    Path game = Files.createDirectories(temp.resolve("game"));
    installer.apply(patch, downloaded, game);

    assertEquals(List.of(game.resolve("SetupAoC.exe").toString(), "-i"), system.installers.get(0));
    assertTrue(Files.notExists(game.resolve("SetupAoC.exe")));
    // a user's own unzipped SetupAoC.exe is accepted as well
    assertEquals(temp.resolve("cache/SetupAoC.exe"), installer.fromFile(patch, exeRef));
  }
}
