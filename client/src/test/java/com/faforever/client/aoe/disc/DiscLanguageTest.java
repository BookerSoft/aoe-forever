package com.faforever.client.aoe.disc;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Locale;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;

public class DiscLanguageTest {

  @TempDir
  Path temp;

  @Test
  void readsTheLanguageDllsVersionResource() throws IOException {
    Path root = Files.createDirectories(temp.resolve("disc"));
    Files.createDirectories(root.resolve("GAME"));
    // a StringFileInfo block as in a version resource: key, then a StringTable header and its key 040704B0
    byte[] key = "StringFileInfo\0".getBytes(StandardCharsets.UTF_16LE);
    byte[] header = {0x10, 0x02, 0x00, 0x00, 0x01, 0x00};
    byte[] table = "040704B0\0".getBytes(StandardCharsets.UTF_16LE);
    byte[] dll = new byte[64 + key.length + header.length + table.length];
    System.arraycopy(key, 0, dll, 64, key.length);
    System.arraycopy(header, 0, dll, 64 + key.length, header.length);
    System.arraycopy(table, 0, dll, 64 + key.length + header.length, table.length);
    Files.write(root.resolve("GAME/LANGUAGE.DLL"), dll);
    assertEquals(Optional.of(Locale.GERMAN), DiscLanguage.detect(new GameDisc(DiscGame.AOE, root)));
  }

  @Test
  void fallsBackToSetupDllAndFolderName() throws IOException {
    Path french = Files.createDirectories(temp.resolve("aoe/fr"));
    Files.write(french.resolve("SETUPFRA.DLL"), new byte[16]);
    assertEquals("fr", DiscLanguage.detect(new GameDisc(DiscGame.AOE, french)).orElseThrow().getLanguage());

    Path uk = Files.createDirectories(temp.resolve("aoe1ror/uk"));
    assertEquals(Optional.of(Locale.UK), DiscLanguage.detect(new GameDisc(DiscGame.ROR, uk)));
    assertEquals(Optional.empty(), DiscLanguage.detect(new GameDisc(DiscGame.ROR, temp)));
  }

  @Test
  void mapsLangIds() {
    assertEquals("ja", DiscLanguage.fromLangId(0x0411).orElseThrow().getLanguage());
    assertEquals("Hant", DiscLanguage.fromLangId(0x0404).orElseThrow().getScript());
    assertEquals("Hans", DiscLanguage.fromLangId(0x0804).orElseThrow().getScript());
    assertEquals(Optional.empty(), DiscLanguage.fromLangId(0x0000));
  }
}
