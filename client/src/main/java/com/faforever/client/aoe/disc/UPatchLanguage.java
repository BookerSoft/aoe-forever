package com.faforever.client.aoe.disc;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.util.Arrays;
import java.util.Locale;
import java.util.Optional;

/**
 * The text language of Rise of Rome with UPatch HD. UPatch HD 1.2 installs English as {@code language_up.dll} in the
 * game folder and ten translations as {@code gamex\language_up_XX.dll}; its own configurator (gamex\Setup.exe)
 * switches language by copying one of those over {@code language_up.dll}. This does the same, keeping the English
 * file as {@code gamex\language_up_EN.dll} so English can be chosen again.
 */
public enum UPatchLanguage {
  ENGLISH("EN", "English", "en"),
  GERMAN("DE", "Deutsch", "de"),
  SPANISH("ES", "Español", "es"),
  FRENCH("FR", "Français", "fr"),
  ITALIAN("IT", "Italiano", "it"),
  PORTUGUESE("PT", "Português", "pt"),
  POLISH("PL", "Polski", "pl"),
  RUSSIAN("RU", "Русский", "ru"),
  CHINESE_SIMPLIFIED("CNs", "简体中文", "zh-Hans"),
  CHINESE_TRADITIONAL("CNt", "繁體中文", "zh-Hant"),
  JAPANESE("JP", "日本語", "ja");

  private final String suffix;
  private final String displayName;
  private final String languageTag;

  UPatchLanguage(String suffix, String displayName, String languageTag) {
    this.suffix = suffix;
    this.displayName = displayName;
    this.languageTag = languageTag;
  }

  public String getDisplayName() {
    return displayName;
  }

  public String getSuffix() {
    return suffix;
  }

  /** The language matching {@code locale} (e.g. the client's or the system's), English when UPatch HD has none. */
  public static UPatchLanguage forLocale(Locale locale) {
    String language = locale.getLanguage();
    if ("zh".equals(language)) {
      boolean traditional = "Hant".equals(locale.getScript())
          || Arrays.asList("TW", "HK", "MO").contains(locale.getCountry());
      return traditional ? CHINESE_TRADITIONAL : CHINESE_SIMPLIFIED;
    }
    return Arrays.stream(values())
        .filter(value -> Locale.forLanguageTag(value.languageTag).getLanguage().equals(language))
        .findFirst()
        .orElse(ENGLISH);
  }

  /** Which language the game folder uses now, if it has UPatch HD and its language file matches a known one. */
  public static Optional<UPatchLanguage> current(Path gameDir) throws IOException {
    Optional<Path> active = CaseInsensitivePaths.find(gameDir, "language_up.dll");
    if (active.isEmpty() || !Files.isRegularFile(active.get())) {
      return Optional.empty();
    }
    for (UPatchLanguage language : values()) {
      Optional<Path> source = CaseInsensitivePaths.find(gameDir, language.sourcePath());
      if (source.isPresent() && Files.isRegularFile(source.get()) && Files.mismatch(source.get(), active.get()) == -1) {
        return Optional.of(language);
      }
    }
    return Optional.empty();
  }

  /** True if {@code gameDir} has UPatch HD's language files. */
  public static boolean isInstalled(Path gameDir) {
    return CaseInsensitivePaths.find(gameDir, "language_up.dll").filter(Files::isRegularFile).isPresent()
        && CaseInsensitivePaths.find(gameDir, "gamex").filter(Files::isDirectory).isPresent();
  }

  /**
   * Makes {@code language} the game's text language.
   *
   * @throws IOException when UPatch HD is not installed in {@code gameDir} or its file for the language is missing
   */
  public void apply(Path gameDir) throws IOException {
    if (!isInstalled(gameDir)) {
      throw new IOException("UPatch HD is not installed in " + gameDir);
    }
    Path active = CaseInsensitivePaths.find(gameDir, "language_up.dll").orElseThrow();
    Path gamex = CaseInsensitivePaths.find(gameDir, "gamex").orElseThrow();
    Path english = CaseInsensitivePaths.find(gameDir, ENGLISH.sourcePath()).orElse(gamex.resolve("language_up_EN.dll"));
    if (!Files.isRegularFile(english) && isNotATranslation(gameDir, active)) {
      // Still UPatch HD's own English file: keep it, so English can be chosen again later
      Files.copy(active, english);
    }
    Path source = CaseInsensitivePaths.find(gameDir, sourcePath())
        .filter(Files::isRegularFile)
        .orElseThrow(() -> new IOException("UPatch HD has no " + displayName + " file (" + sourcePath() + ")"));
    if (Files.mismatch(source, active) != -1) {
      Files.copy(source, active, StandardCopyOption.REPLACE_EXISTING);
    }
  }

  private String sourcePath() {
    return "gamex\\language_up_" + suffix + ".dll";
  }

  private static boolean isNotATranslation(Path gameDir, Path active) throws IOException {
    for (UPatchLanguage language : values()) {
      if (language == ENGLISH) {
        continue;
      }
      Optional<Path> source = CaseInsensitivePaths.find(gameDir, language.sourcePath());
      if (source.isPresent() && Files.isRegularFile(source.get()) && Files.mismatch(source.get(), active) == -1) {
        return false;
      }
    }
    return true;
  }

  @Override
  public String toString() {
    return displayName;
  }
}
