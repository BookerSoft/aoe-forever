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
import java.util.Optional;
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
    return new GamePatch("t", "Test patch", "TestPatch.exe", PatchInstaller.sha256(file), urls);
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
    assertEquals(Optional.empty(), GamePatch.forGame(DiscGame.AOE));
    assertEquals("UPatch-HD-1.2-R4-Setup.exe", GamePatch.forGame(DiscGame.ROR).orElseThrow().fileName());
    GamePatch aoe2 = GamePatch.forGame(DiscGame.AOK).orElseThrow();
    assertEquals(aoe2, GamePatch.forGame(DiscGame.AOC).orElseThrow());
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
}
