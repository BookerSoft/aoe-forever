package com.faforever.client.fa;

import org.springframework.beans.factory.InitializingBean;
import org.springframework.stereotype.Component;

/**
 * With the wine bundled in the app: gets its prefix ready (created, DirectPlay installed) in the background when
 * the client starts, so the first game does not wait for it. A launch that comes first waits for it to finish.
 */
@Component
public class WinePrefixWarmup implements InitializingBean {

  @Override
  public void afterPropertiesSet() {
    if (!WineSupport.needsWine()) {
      return;
    }
    Thread thread = new Thread(() -> {
      clearQuarantine();
      WinePrefixSetup.ensureReadyOnce();
    }, "wine-prefix-setup");
    thread.setDaemon(true);
    thread.start();
  }

  /**
   * An app downloaded in a browser carries the quarantine flag on every file, and macOS then refuses to run the
   * bundled wine's unsigned x86_64 programs. Removing it from the wine folder does not touch the app's signature.
   */
  private static void clearQuarantine() {
    if (!com.faforever.client.os.OperatingSystem.isMacOSX()) {
      return;
    }
    WineSupport.bundledWineRoot().ifPresent(root -> {
      try {
        new ProcessBuilder("/usr/bin/xattr", "-dr", "com.apple.quarantine", root.toString())
            .redirectErrorStream(true).redirectOutput(ProcessBuilder.Redirect.DISCARD).start().waitFor();
      } catch (java.io.IOException e) {
        // read-only app location: the README's xattr command does the same
      } catch (InterruptedException e) {
        Thread.currentThread().interrupt();
      }
    });
  }
}
