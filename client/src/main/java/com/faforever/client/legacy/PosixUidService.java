package com.faforever.client.legacy;

import com.faforever.client.os.OsUtils;
import org.springframework.context.annotation.Lazy;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;


@Lazy
@Service
@Profile({"linux", "mac"})
public class PosixUidService implements UidService {

  @Override
  public String generate(String sessionId, Path logFile) throws IOException {
    String uidDir = System.getProperty("nativeDir", "lib");
    Path uidPath = Paths.get(uidDir).resolve("faf-uid");
    if (!Files.isExecutable(uidPath)) {
      // AoE Forever: TAF publishes no faf-uid for macOS. Our server runs without the policy server
      // (USE_POLICY_SERVER: false), which accepts any unique id, so send a stable placeholder.
      return "aoef-no-uid";
    }
    return OsUtils.execAndGetOutput(uidPath.toAbsolutePath().toString(), sessionId);
  }
}
