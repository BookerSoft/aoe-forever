package com.faforever.client.os;

import org.junit.jupiter.api.Test;

import java.util.HashMap;
import java.util.Locale;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

public class HostLocaleTest {

  @Test
  void posixNames() {
    assertEquals("de_DE.UTF-8", HostLocale.posixName(Locale.GERMANY));
    assertEquals("ja_JP.UTF-8", HostLocale.posixName(Locale.JAPANESE));
    assertEquals("zh_TW.UTF-8", HostLocale.posixName(Locale.forLanguageTag("zh-Hant")));
    assertEquals("fr_FR.UTF-8", HostLocale.posixName(Locale.FRENCH));
  }

  @Test
  void keepsALocaleTheEnvironmentAlreadyHas() {
    Map<String, String> environment = new HashMap<>(Map.of("LANG", "pl_PL.UTF-8"));
    HostLocale.applyTo(environment);
    assertEquals("pl_PL.UTF-8", environment.get("LANG"));

    Map<String, String> finder = new HashMap<>();
    HostLocale.applyTo(finder);
    assertTrue(finder.get("LANG").endsWith(".UTF-8"));
  }
}
