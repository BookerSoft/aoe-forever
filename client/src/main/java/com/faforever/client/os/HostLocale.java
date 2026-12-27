package com.faforever.client.os;

import java.util.Locale;
import java.util.Map;

/**
 * The locale of the Mac or Linux desktop, for Wine. Apps opened from the Finder get no LANG, so Wine would fall back to
 * en_US; the games (and their setups) then show the wrong code page for e.g. Japanese, Chinese, Korean or Russian text.
 * Read from the JVM's startup properties, which the client's own UI language ({@link Locale#setDefault}) does not
 * change.
 */
public final class HostLocale {

  private static final Map<String, String> DEFAULT_COUNTRY = Map.ofEntries(
      Map.entry("en", "US"), Map.entry("ja", "JP"), Map.entry("ko", "KR"), Map.entry("zh", "CN"),
      Map.entry("sv", "SE"), Map.entry("da", "DK"), Map.entry("cs", "CZ"), Map.entry("el", "GR"),
      Map.entry("uk", "UA"), Map.entry("nb", "NO"), Map.entry("ca", "ES"), Map.entry("sl", "SI"),
      Map.entry("et", "EE"), Map.entry("he", "IL"), Map.entry("ar", "SA"), Map.entry("vi", "VN"),
      Map.entry("hi", "IN"), Map.entry("fa", "IR"), Map.entry("sr", "RS"));

  private HostLocale() {
  }

  /** The desktop's locale, e.g. de-DE or zh-Hant-TW. */
  public static Locale get() {
    String language = System.getProperty("user.language", "en");
    String script = System.getProperty("user.script", "");
    String country = System.getProperty("user.country", System.getProperty("user.region", ""));
    try {
      return new Locale.Builder().setLanguage(language).setScript(script).setRegion(country).build();
    } catch (java.util.IllformedLocaleException e) {
      return Locale.forLanguageTag(language);
    }
  }

  /** {@code locale} as a POSIX locale name for LANG, e.g. de_DE.UTF-8 or zh_TW.UTF-8. */
  public static String posixName(Locale locale) {
    String language = locale.getLanguage().isEmpty() ? "en" : locale.getLanguage();
    String country = locale.getCountry();
    if (country.isEmpty() && "zh".equals(language)) {
      country = "Hant".equals(locale.getScript()) ? "TW" : "CN";
    }
    if (country.isEmpty()) {
      country = DEFAULT_COUNTRY.getOrDefault(language, language.toUpperCase(Locale.ROOT));
    }
    return language + "_" + country + ".UTF-8";
  }

  /**
   * Gives a Wine process the desktop's locale (LANG) unless its environment already names one, as a terminal or a
   * Linux session does.
   */
  public static void applyTo(Map<String, String> environment) {
    if (isSet(environment.get("LC_ALL")) || isSet(environment.get("LANG"))) {
      return;
    }
    environment.put("LANG", posixName(get()));
  }

  private static boolean isSet(String value) {
    return value != null && !value.isBlank();
  }
}
