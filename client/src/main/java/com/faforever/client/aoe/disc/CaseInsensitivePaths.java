package com.faforever.client.aoe.disc;

import java.io.IOException;
import java.nio.file.DirectoryStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Optional;

/**
 * Discs are ISO 9660/Joliet: names may show up upper case, lower case or mixed depending on the OS and mount
 * options. The setup scripts use Windows paths with backslashes; resolve them one segment at a time, ignoring case.
 */
public final class CaseInsensitivePaths {
  private CaseInsensitivePaths() {
  }

  public static Optional<Path> find(Path root, String windowsPath) {
    Path current = root;
    for (String segment : windowsPath.split("[\\\\/]")) {
      if (segment.isEmpty()) {
        continue;
      }
      Path exact = current.resolve(segment);
      if (Files.exists(exact)) {
        current = exact;
        continue;
      }
      Optional<Path> match = findChild(current, segment);
      if (match.isEmpty()) {
        return Optional.empty();
      }
      current = match.get();
    }
    return Optional.of(current);
  }

  private static Optional<Path> findChild(Path dir, String name) {
    if (!Files.isDirectory(dir)) {
      return Optional.empty();
    }
    try (DirectoryStream<Path> children = Files.newDirectoryStream(dir)) {
      for (Path child : children) {
        if (child.getFileName().toString().equalsIgnoreCase(name)) {
          return Optional.of(child);
        }
      }
    } catch (IOException e) {
      return Optional.empty();
    }
    return Optional.empty();
  }

  /** Turns a manifest install path into a path under {@code installDir}, reusing folders that differ only in case. */
  public static Path target(Path installDir, String windowsPath) {
    Path current = installDir;
    String[] segments = windowsPath.split("[\\\\/]");
    for (int i = 0; i < segments.length; i++) {
      String segment = segments[i];
      if (segment.isEmpty()) {
        continue;
      }
      Optional<Path> existing = findChild(current, segment);
      current = existing.orElse(current.resolve(segment));
    }
    return current;
  }
}
