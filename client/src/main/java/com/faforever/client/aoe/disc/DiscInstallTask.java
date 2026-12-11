package com.faforever.client.aoe.disc;

import com.faforever.client.task.CompletableTask;

import java.nio.file.Path;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * Runs {@link DiscInstaller} in the client's task list, with progress shown like downloads, then downloads and runs
 * the community patch of each installed game that has one ({@link GamePatch}).
 */
public class DiscInstallTask extends CompletableTask<DiscInstallTask.Result> {

  /**
   * @param patchFailures patches that could not be downloaded or applied, with the reason; the user can pick a
   *                      downloaded copy instead
   */
  public record Result(DiscInstaller.Report report, List<GamePatch> patchesApplied,
                       Map<GamePatch, String> patchFailures) {
  }

  private final DiscInstaller installer;
  private final PatchInstaller patchInstaller;
  private final List<GameDisc> discs;
  private final DiscInstaller.Options options;
  private final boolean applyPatches;

  public DiscInstallTask(DiscInstaller installer, PatchInstaller patchInstaller, List<GameDisc> discs,
                         DiscInstaller.Options options, boolean applyPatches, String title) {
    super(Priority.HIGH);
    this.installer = installer;
    this.patchInstaller = patchInstaller;
    this.discs = discs;
    this.options = options;
    this.applyPatches = applyPatches;
    updateTitle(title);
  }

  @Override
  protected Result call() throws Exception {
    DiscInstaller.Report report = installer.install(discs, options, (file, done, total) -> {
      updateMessage(file);
      updateProgress(done, Math.max(total, 1));
    }, this::isCancelled);

    List<GamePatch> applied = new ArrayList<>();
    Map<GamePatch, String> failures = new LinkedHashMap<>();
    if (!applyPatches) {
      return new Result(report, applied, failures);
    }
    Set<GamePatch> patches = new LinkedHashSet<>();
    report.executables().keySet().forEach(game -> GamePatch.forGame(game).ifPresent(patches::add));
    Path installDir = options.installDir().toAbsolutePath().normalize();
    for (GamePatch patch : patches) {
      try {
        updateMessage(patch.name());
        updateProgress(0, 1);
        Path setup = patchInstaller.download(patch, (done, total) -> updateProgress(done, Math.max(total, done + 1)),
            this::isCancelled);
        updateMessage(patch.name() + ": installing");
        patchInstaller.apply(patch, setup, installDir);
        applied.add(patch);
      } catch (InterruptedException e) {
        throw e;
      } catch (Exception e) {
        failures.put(patch, e.getMessage());
      }
    }
    return new Result(report, applied, failures);
  }
}
