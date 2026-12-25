package com.faforever.client.aoe.disc;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.MessageDigest;
import java.util.HexFormat;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Random;

import static org.junit.jupiter.api.Assertions.assertArrayEquals;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

public class CabArchiveTest {

  /**
   * SHA-256 of the data split over dir\f0.bin..f3.bin in the LZX fixtures: 130 KB of text and binary with E8 bytes,
   * compressed by a test encoder (verbatim blocks with a 32 KB window; aligned-offset blocks with 64 KB) and checked
   * against cabextract.
   */
  private static final String LZX_FIXTURE_SHA256 = "0a2df7dbbb158755a7344cafb28da548b6c83fb16a96c3b234d64669bd7735b2";

  @TempDir
  Path temp;

  private Path resource(String name) throws IOException {
    Path file = temp.resolve(name);
    try (InputStream in = getClass().getResourceAsStream("/aoe/disc/" + name)) {
      Files.copy(in, file);
    }
    return file;
  }

  private String extractAll(CabArchive cab) throws Exception {
    Map<CabArchive.Entry, Path> targets = new LinkedHashMap<>();
    for (CabArchive.Entry entry : cab.getEntries()) {
      targets.put(entry, temp.resolve("out").resolve(entry.name().replace('\\', '/')));
    }
    cab.extract(targets, bytes -> { }, () -> false);
    MessageDigest digest = MessageDigest.getInstance("SHA-256");
    for (int i = 0; i < 4; i++) {
      digest.update(Files.readAllBytes(targets.get(cab.find("DIR/f" + i + ".bin").orElseThrow())));
    }
    return HexFormat.of().formatHex(digest.digest());
  }

  @Test
  public void decodesLzxVerbatimBlocks() throws Exception {
    CabArchive cab = CabArchive.open(resource("lzx-verbatim.cab"));
    assertEquals(4, cab.getEntries().size());
    assertEquals(LZX_FIXTURE_SHA256, extractAll(cab));
  }

  @Test
  public void decodesLzxAlignedOffsetBlocks() throws Exception {
    assertEquals(LZX_FIXTURE_SHA256, extractAll(CabArchive.open(resource("lzx-aligned.cab"))));
  }

  @Test
  public void decodesMszipAndStoredAcrossBlocks() throws Exception {
    Random random = new Random(7);
    ByteArrayOutputStream text = new ByteArrayOutputStream();
    while (text.size() < 100_000) {
      text.writeBytes(("line " + random.nextInt(500) + " of the campaign script\r\n").getBytes(StandardCharsets.US_ASCII));
    }
    byte[] noise = new byte[40_000];
    random.nextBytes(noise);
    Map<String, byte[]> files = new LinkedHashMap<>();
    files.put("AI\\AI.txt", new byte[0]);
    files.put("DATA\\graphics.drs", text.toByteArray());
    files.put("DATA\\noise.bin", noise);
    for (int compression : new int[]{TestCabWriter.STORED, TestCabWriter.MSZIP}) {
      Path file = temp.resolve("t" + compression + ".cab");
      Files.write(file, TestCabWriter.write(files, compression));
      CabArchive cab = CabArchive.open(file);
      Map<CabArchive.Entry, Path> targets = new LinkedHashMap<>();
      // only some members: the folder is decoded once, up to the last wanted byte
      targets.put(cab.find("data/GRAPHICS.DRS").orElseThrow(), temp.resolve(compression + "/g.drs"));
      targets.put(cab.find("ai\\ai.txt").orElseThrow(), temp.resolve(compression + "/ai.txt"));
      long[] progress = {0};
      cab.extract(targets, bytes -> progress[0] = bytes, () -> false);
      assertArrayEquals(text.toByteArray(), Files.readAllBytes(temp.resolve(compression + "/g.drs")));
      assertEquals(0, Files.size(temp.resolve(compression + "/ai.txt")));
      assertEquals(text.size(), progress[0]);
    }
  }

  @Test
  public void cancellingStopsExtraction() throws Exception {
    Path file = temp.resolve("c.cab");
    Files.write(file, TestCabWriter.write(Map.of("a.bin", new byte[200_000]), TestCabWriter.MSZIP));
    CabArchive cab = CabArchive.open(file);
    assertThrows(InterruptedException.class, () -> cab.extract(
        Map.of(cab.getEntries().get(0), temp.resolve("a.bin")), bytes -> { }, () -> true));
  }

  @Test
  public void rejectsFilesThatAreNotCabinets() throws IOException {
    Path file = Files.writeString(temp.resolve("x.cab"), "not a cabinet");
    assertThrows(IOException.class, () -> CabArchive.open(file));
  }
}
