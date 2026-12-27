package com.faforever.client.aoe.disc;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.DirectoryStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * The language of a game's setup on a disc. Compilation discs and the "international" ISOs on the Internet Archive
 * carry the same game in several languages, each in its own folder; the installer asks which to install. Read, in
 * order, from the version resource of the game's language DLL, from the setup's SETUPxxx.DLL suffix (ENU, DEU, ...),
 * and from the folder names (uk, de, german, ...).
 */
public final class DiscLanguage {

  private static final List<String> LANGUAGE_DLLS = List.of(
      "GAME\\LANGUAGE.DLL", "GAME\\LANGUA_1.DLL", "GAME\\LANGUAGE_X1.DLL", "LANGUAGE.DLL");
  private static final Pattern SETUP_DLL = Pattern.compile("(?i)SETUP([A-Z]{3})\\.DLL");
  private static final Pattern TRANSLATION_KEY = Pattern.compile("StringFileInfo[\\s\\S]{1,12}?([0-9A-Fa-f]{4})[0-9A-Fa-f]{4}\u0000");

  /** Windows three-letter language codes, as in SETUPENU.DLL. */
  private static final Map<String, String> WINDOWS_CODES = Map.ofEntries(
      Map.entry("ENU", "en-US"), Map.entry("ENG", "en-GB"), Map.entry("DEU", "de"), Map.entry("FRA", "fr"),
      Map.entry("ESN", "es"), Map.entry("ESP", "es"), Map.entry("ITA", "it"), Map.entry("JPN", "ja"),
      Map.entry("KOR", "ko"), Map.entry("CHS", "zh-Hans"), Map.entry("CHT", "zh-Hant"), Map.entry("PTB", "pt-BR"),
      Map.entry("PTG", "pt-PT"), Map.entry("NLD", "nl"), Map.entry("SVE", "sv"), Map.entry("DAN", "da"),
      Map.entry("NOR", "nb"), Map.entry("FIN", "fi"), Map.entry("PLK", "pl"), Map.entry("RUS", "ru"),
      Map.entry("CSY", "cs"), Map.entry("HUN", "hu"), Map.entry("TRK", "tr"), Map.entry("ELL", "el"));

  /** Folder names used for a language's copy of the game. */
  private static final Map<String, String> FOLDER_NAMES = Map.ofEntries(
      Map.entry("uk", "en-GB"), Map.entry("us", "en-US"), Map.entry("en", "en"), Map.entry("eng", "en"),
      Map.entry("english", "en"), Map.entry("de", "de"), Map.entry("ger", "de"), Map.entry("german", "de"),
      Map.entry("deutsch", "de"), Map.entry("fr", "fr"), Map.entry("fra", "fr"), Map.entry("french", "fr"),
      Map.entry("es", "es"), Map.entry("spa", "es"), Map.entry("spanish", "es"), Map.entry("espanol", "es"),
      Map.entry("it", "it"), Map.entry("ita", "it"), Map.entry("italian", "it"), Map.entry("jp", "ja"),
      Map.entry("ja", "ja"), Map.entry("jpn", "ja"), Map.entry("japanese", "ja"), Map.entry("kr", "ko"),
      Map.entry("ko", "ko"), Map.entry("kor", "ko"), Map.entry("korean", "ko"), Map.entry("nl", "nl"),
      Map.entry("dutch", "nl"), Map.entry("sv", "sv"), Map.entry("swedish", "sv"), Map.entry("pl", "pl"),
      Map.entry("polish", "pl"), Map.entry("ru", "ru"), Map.entry("russian", "ru"), Map.entry("pt", "pt"),
      Map.entry("br", "pt-BR"), Map.entry("portuguese", "pt"), Map.entry("brazilian", "pt-BR"),
      Map.entry("cn", "zh-Hans"), Map.entry("chs", "zh-Hans"), Map.entry("tw", "zh-Hant"),
      Map.entry("cht", "zh-Hant"), Map.entry("chinese", "zh"), Map.entry("da", "da"), Map.entry("danish", "da"),
      Map.entry("fi", "fi"), Map.entry("finnish", "fi"), Map.entry("no", "nb"), Map.entry("norwegian", "nb"),
      Map.entry("cz", "cs"), Map.entry("czech", "cs"), Map.entry("hu", "hu"), Map.entry("hungarian", "hu"));

  private DiscLanguage() {
  }

  /** The setup's language, if it can be told. */
  public static Optional<Locale> detect(GameDisc disc) {
    for (String dll : LANGUAGE_DLLS) {
      Optional<Path> file = CaseInsensitivePaths.find(disc.root(), dll).filter(Files::isRegularFile);
      if (file.isPresent()) {
        Optional<Locale> locale = fromVersionResource(file.get());
        if (locale.isPresent()) {
          return locale;
        }
      }
    }
    Optional<Locale> setup = fromSetupDll(disc.root());
    if (setup.isPresent()) {
      return setup;
    }
    for (Path dir = disc.root(); dir != null && dir.getFileName() != null; dir = dir.getParent()) {
      String tag = FOLDER_NAMES.get(dir.getFileName().toString().toLowerCase(Locale.ROOT));
      if (tag != null) {
        return Optional.of(Locale.forLanguageTag(tag));
      }
    }
    return Optional.empty();
  }

  private static Optional<Locale> fromSetupDll(Path root) {
    try (DirectoryStream<Path> files = Files.newDirectoryStream(root)) {
      for (Path file : files) {
        Matcher matcher = SETUP_DLL.matcher(file.getFileName().toString());
        if (matcher.matches()) {
          String tag = WINDOWS_CODES.get(matcher.group(1).toUpperCase(Locale.ROOT));
          if (tag != null) {
            return Optional.of(Locale.forLanguageTag(tag));
          }
        }
      }
    } catch (IOException | SecurityException e) {
      return Optional.empty();
    }
    return Optional.empty();
  }

  /** The language of a DLL's version resource: its StringFileInfo table key, e.g. 040704B0 for German. */
  static Optional<Locale> fromVersionResource(Path dll) {
    try {
      byte[] bytes = Files.readAllBytes(dll);
      for (int offset = 0; offset < 2; offset++) {
        String text = new String(bytes, offset, bytes.length - offset, StandardCharsets.UTF_16LE);
        Matcher matcher = TRANSLATION_KEY.matcher(text);
        while (matcher.find()) {
          Optional<Locale> locale = fromLangId(Integer.parseInt(matcher.group(1), 16));
          if (locale.isPresent()) {
            return locale;
          }
        }
      }
    } catch (IOException | RuntimeException e) {
      return Optional.empty();
    }
    return Optional.empty();
  }

  /** A Windows LANGID (primary language in the low 10 bits, sublanguage above) as a locale. */
  static Optional<Locale> fromLangId(int langId) {
    int primary = langId & 0x3FF;
    int sub = langId >> 10;
    String tag = switch (primary) {
      case 0x09 -> sub == 2 ? "en-GB" : "en-US";
      case 0x07 -> "de";
      case 0x0C -> "fr";
      case 0x0A -> "es";
      case 0x10 -> "it";
      case 0x11 -> "ja";
      case 0x12 -> "ko";
      case 0x04 -> sub == 1 || sub == 3 || sub == 5 ? "zh-Hant" : "zh-Hans";
      case 0x16 -> sub == 1 ? "pt-BR" : "pt-PT";
      case 0x13 -> "nl";
      case 0x1D -> "sv";
      case 0x06 -> "da";
      case 0x14 -> "nb";
      case 0x0B -> "fi";
      case 0x15 -> "pl";
      case 0x19 -> "ru";
      case 0x05 -> "cs";
      case 0x0E -> "hu";
      case 0x1F -> "tr";
      case 0x08 -> "el";
      default -> null;
    };
    return Optional.ofNullable(tag).map(Locale::forLanguageTag);
  }

  /** How the installer names a language: in that language, e.g. "Deutsch", "日本語", "English (United Kingdom)". */
  public static String displayName(Optional<Locale> locale) {
    return locale.map(l -> {
      String name = l.getDisplayName(l);
      return name.isEmpty() ? l.toLanguageTag() : Character.toUpperCase(name.charAt(0)) + name.substring(1);
    }).orElse("?");
  }
}
