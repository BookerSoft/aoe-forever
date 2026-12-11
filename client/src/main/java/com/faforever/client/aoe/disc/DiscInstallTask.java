package com.faforever.client.aoe.disc;

import com.faforever.client.task.CompletableTask;

import java.util.List;

/** Runs {@link DiscInstaller} in the client's task list, with progress shown like downloads. */
public class DiscInstallTask extends CompletableTask<DiscInstaller.Report> {

  private final DiscInstaller installer;
  private final List<GameDisc> discs;
  private final DiscInstaller.Options options;

  public DiscInstallTask(DiscInstaller installer, List<GameDisc> discs, DiscInstaller.Options options, String title) {
    super(Priority.HIGH);
    this.installer = installer;
    this.discs = discs;
    this.options = options;
    updateTitle(title);
  }

  @Override
  protected DiscInstaller.Report call() throws Exception {
    return installer.install(discs, options, (file, done, total) -> {
      updateMessage(file);
      updateProgress(done, Math.max(total, 1));
    }, this::isCancelled);
  }
}
