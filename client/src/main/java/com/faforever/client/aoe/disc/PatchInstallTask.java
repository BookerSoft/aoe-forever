package com.faforever.client.aoe.disc;

import com.faforever.client.task.CompletableTask;

import java.nio.file.Path;

/** Applies a {@link GamePatch} from a file the user downloaded themselves (an installer or the mirror's .zip). */
public class PatchInstallTask extends CompletableTask<Void> {

  private final PatchInstaller patchInstaller;
  private final GamePatch patch;
  private final Path file;
  private final Path installDir;

  public PatchInstallTask(PatchInstaller patchInstaller, GamePatch patch, Path file, Path installDir) {
    super(Priority.HIGH);
    this.patchInstaller = patchInstaller;
    this.patch = patch;
    this.file = file;
    this.installDir = installDir;
    updateTitle(patch.name());
  }

  @Override
  protected Void call() throws Exception {
    updateMessage(patch.name() + ": installing");
    patchInstaller.apply(patch, patchInstaller.fromFile(patch, file), installDir);
    return null;
  }
}
