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
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;

public class UPatchLanguageTest {

  @TempDir
  Path game;

  private void upatch() throws IOException {
    Files.createDirectories(game.resolve("gamex"));
    Files.writeString(game.resolve("language_up.dll"), "english", StandardCharsets.US_ASCII);
    for (UPatchLanguage language : UPatchLanguage.values()) {
      if (language != UPatchLanguage.ENGLISH) {
        Files.writeString(game.resolve("gamex/language_up_" + language.getSuffix() + ".dll"), language.name());
      }
    }
  }

  @Test
  void switchesAndKeepsEnglish() throws IOException {
    upatch();
    UPatchLanguage.GERMAN.apply(game);
    assertEquals("GERMAN", Files.readString(game.resolve("language_up.dll")));
    assertEquals("english", Files.readString(game.resolve("gamex/language_up_EN.dll")));
    assertEquals(Optional.of(UPatchLanguage.GERMAN), UPatchLanguage.current(game));

    UPatchLanguage.JAPANESE.apply(game);
    assertEquals("english", Files.readString(game.resolve("gamex/language_up_EN.dll")));
    UPatchLanguage.ENGLISH.apply(game);
    assertEquals("english", Files.readString(game.resolve("language_up.dll")));
    assertEquals(Optional.of(UPatchLanguage.ENGLISH), UPatchLanguage.current(game));
  }

  @Test
  void refusesWithoutUPatch() {
    assertFalse(UPatchLanguage.isInstalled(game));
    assertThrows(IOException.class, () -> UPatchLanguage.FRENCH.apply(game));
  }

  @Test
  void picksFromLocale() {
    assertEquals(UPatchLanguage.GERMAN, UPatchLanguage.forLocale(Locale.GERMANY));
    assertEquals(UPatchLanguage.PORTUGUESE, UPatchLanguage.forLocale(Locale.forLanguageTag("pt-BR")));
    assertEquals(UPatchLanguage.CHINESE_TRADITIONAL, UPatchLanguage.forLocale(Locale.TAIWAN));
    assertEquals(UPatchLanguage.CHINESE_SIMPLIFIED, UPatchLanguage.forLocale(Locale.CHINA));
    assertEquals(UPatchLanguage.ENGLISH, UPatchLanguage.forLocale(Locale.forLanguageTag("ko")));
  }
}
