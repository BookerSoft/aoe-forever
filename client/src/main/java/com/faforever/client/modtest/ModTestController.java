package com.faforever.client.modtest;

import com.faforever.client.fa.TotalAnnihilationService;
import com.faforever.client.fa.WinePrefixSetup;
import com.faforever.client.fa.WineSupport;
import com.faforever.client.fx.AbstractViewController;
import com.faforever.client.fx.JavaFxUtil;
import com.faforever.client.fx.PlatformService;
import com.faforever.client.game.KnownFeaturedMod;
import com.faforever.client.main.event.NavigateEvent;
import com.faforever.client.preferences.PreferencesService;
import com.faforever.client.preferences.TotalAnnihilationPrefs;
import com.faforever.client.preferences.ui.WineSettingsWindow;
import com.faforever.client.ui.preferences.event.GameDirectoryChooseEvent;
import com.google.common.eventbus.EventBus;
import javafx.event.ActionEvent;
import javafx.geometry.Insets;
import javafx.geometry.Pos;
import javafx.scene.Node;
import javafx.scene.Scene;
import javafx.scene.control.Button;
import javafx.scene.control.Label;
import javafx.scene.control.TextArea;
import javafx.scene.layout.HBox;
import javafx.scene.layout.VBox;
import javafx.stage.Stage;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.config.ConfigurableBeanFactory;
import org.springframework.context.annotation.Scope;
import org.springframework.stereotype.Component;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.TimeUnit;
import java.util.stream.Stream;

/**
 * "Mod Test" tab (from taf-arm64, for the Age of Empires games): for each game, checks what a local launch needs
 * (install, Wine, DirectPlay, .NET for UPatch HD, the DirectPlay lobby registration) and starts the game on its own,
 * without the lobby, so a setup can be tried without hosting.
 */
@Component
@Scope(ConfigurableBeanFactory.SCOPE_PROTOTYPE)
@Slf4j
@RequiredArgsConstructor
public class ModTestController extends AbstractViewController<Node> {

  private final PreferencesService preferencesService;
  private final TotalAnnihilationService totalAnnihilationService;
  private final PlatformService platformService;
  private final EventBus eventBus;

  public VBox modTestRoot;
  public VBox rowsBox;
  public Label statusLabel;
  public Button recheckButton;
  public Button wineSettingsButton;
  public Button wineSetupButton;

  /** The last Mod Test log per game, for "Open log". */
  private final Map<String, Path> lastLogs = new ConcurrentHashMap<>();
  private volatile List<GameReport> lastReports = List.of();
  private boolean checkedOnce;

  record Check(boolean ok, String text) {
  }

  record GameReport(KnownFeaturedMod game, List<Check> checks, Path folder) {
  }

  @Override
  public Node getRoot() {
    return modTestRoot;
  }

  @Override
  protected void onDisplay(NavigateEvent navigateEvent) {
    if (!checkedOnce) {
      checkedOnce = true;
      recheck();
    }
  }

  /** Called by FXMLLoader: the Wine buttons only exist where the games run through Wine. */
  public void initialize() {
    boolean wine = WineSupport.needsWine();
    wineSettingsButton.setVisible(wine);
    wineSettingsButton.setManaged(wine);
    wineSetupButton.setVisible(wine);
    wineSetupButton.setManaged(wine);
  }

  public void onRecheck(ActionEvent event) {
    recheck();
  }

  public void onWineSettings(ActionEvent event) {
    new WineSettingsWindow(modTestRoot.getScene().getWindow()).show();
  }

  /**
   * Sets up the prefix (wineboot, DirectPlay, .NET Framework 4.8) and writes the DirectPlay lobby registration of
   * every installed game, showing winetricks' output, then checks again.
   */
  public void onWineSetup(ActionEvent event) {
    TextArea output = new TextArea();
    output.setEditable(false);
    output.setWrapText(true);
    output.setPrefSize(720, 420);
    Stage stage = new Stage();
    stage.initOwner(modTestRoot.getScene().getWindow());
    stage.setTitle("Set up Wine");
    VBox box = new VBox(8, new Label("Prefix: " + WinePrefixSetup.prefix()), output);
    box.setPadding(new Insets(10));
    stage.setScene(new Scene(box));
    stage.show();
    wineSetupButton.setDisable(true);

    List<KnownFeaturedMod> installed = lastReports.stream()
        .filter(report -> report.folder() != null)
        .map(GameReport::game)
        .toList();
    CompletableFuture.supplyAsync(() -> {
      java.util.function.Consumer<String> print = line -> JavaFxUtil.runLater(() -> output.appendText(line + "\n"));
      boolean ok = WinePrefixSetup.setUp(print);
      for (KnownFeaturedMod game : installed) {
        print.accept("Registering DirectPlay for " + WineSettingsWindow.gameName(game) + " ...");
        try {
          int exit = totalAnnihilationService.registerDplay(game.getTechnicalName());
          print.accept(exit == 0 ? "Registered." : "Registration failed (exit " + exit + ").");
          ok &= exit == 0;
        } catch (IOException e) {
          print.accept("Registration failed: " + e.getMessage());
          ok = false;
        } catch (InterruptedException e) {
          Thread.currentThread().interrupt();
          return false;
        }
      }
      sleepForRegistryFlush();
      return ok;
    }).whenComplete((ok, throwable) -> JavaFxUtil.runLater(() -> {
      wineSetupButton.setDisable(false);
      if (throwable != null) {
        log.warn("Mod Test: Wine setup failed", throwable);
        output.appendText("Wine setup failed: " + throwable.getMessage() + "\n");
      } else {
        output.appendText(Boolean.TRUE.equals(ok) ? "\nDone: Wine is set up.\n" : "\nSetup did not finish; see above.\n");
      }
      recheck();
    }));
  }

  /** Wine writes the registry to system.reg a few seconds after its last process exits. */
  private static void sleepForRegistryFlush() {
    try {
      TimeUnit.SECONDS.sleep(4);
    } catch (InterruptedException e) {
      Thread.currentThread().interrupt();
    }
  }

  private void recheck() {
    recheckButton.setDisable(true);
    statusLabel.setText("Checking…");
    CompletableFuture.supplyAsync(() -> KnownFeaturedMod.ageOfEmpiresGames().stream().map(this::check).toList())
        .whenComplete((reports, throwable) -> JavaFxUtil.runLater(() -> {
          recheckButton.setDisable(false);
          rowsBox.getChildren().clear();
          if (throwable != null) {
            log.warn("Mod Test: check failed", throwable);
            statusLabel.setText("Check failed: " + throwable.getMessage());
            return;
          }
          lastReports = reports;
          long problems = reports.stream().filter(r -> r.checks().stream().anyMatch(c -> !c.ok())).count();
          statusLabel.setText(reports.size() + " games checked; " + (problems == 0 ? "all ready." : problems + " with problems."));
          reports.forEach(report -> rowsBox.getChildren().add(row(report)));
        }));
  }

  // ------------------------------------------------------------------ checks (off the FX thread)

  GameReport check(KnownFeaturedMod game) {
    List<Check> checks = new ArrayList<>();
    TotalAnnihilationPrefs prefs = preferencesService.getTotalAnnihilation(game.getTechnicalName());
    Path exe = prefs == null ? null : prefs.getInstalledExePath();
    Path folder = exe == null ? null : prefs.getInstalledPath();
    if (exe == null) {
      checks.add(new Check(false, "No installation folder set (use Set up…)"));
    } else if (!Files.isRegularFile(exe)) {
      checks.add(new Check(false, "Game executable missing: " + exe));
      folder = folder != null && Files.isDirectory(folder) ? folder : null;
    } else {
      checks.add(new Check(true, "Game executable: " + exe));
    }

    if (WineSupport.needsWine()) {
      checks.add(checkWine());
      Path prefix = WinePrefixSetup.prefix();
      if (!Files.isRegularFile(prefix.resolve("system.reg"))) {
        checks.add(new Check(false, "No Wine prefix at " + prefix + " yet (use Set up Wine)"));
      } else {
        checks.add(WinePrefixSetup.hasNativeDirectPlay(prefix)
            ? new Check(true, "Microsoft's DirectPlay installed in " + prefix)
            : new Check(false, "DirectPlay is Wine's builtin in " + prefix + " (use Set up Wine)"));
        if (game == KnownFeaturedMod.AOE || game == KnownFeaturedMod.ROR) {
          checks.add(WinePrefixSetup.hasDotNetFramework(prefix)
              ? new Check(true, ".NET Framework 4.x installed (UPatch HD)")
              : new Check(false, "No .NET Framework 4.8: UPatch HD needs it (use Set up Wine)"));
        }
        checks.add(checkDplayRegistration(game, prefix));
      }
    }
    return new GameReport(game, checks, folder);
  }

  private Check checkWine() {
    String wine = WineSupport.wineBinary();
    Path resolved = null;
    if (wine.contains("/")) {
      resolved = Path.of(wine);
    } else {
      for (String dir : System.getenv().getOrDefault("PATH", "").split(":")) {
        Path candidate = Path.of(dir, wine);
        if (Files.isExecutable(candidate)) {
          resolved = candidate;
          break;
        }
      }
    }
    return resolved != null && Files.isExecutable(resolved)
        ? new Check(true, "Wine: " + resolved + (WineSupport.usesBundledWine() ? " (bundled AoE Wine CX)" : ""))
        : new Check(false, "Wine not found (" + wine + ")");
  }

  /** The game's key under DirectPlay\Applications, as the launcher writes it (launcher/libs/aoeprofile/GameProfile.h). */
  static String dplayRegistryName(KnownFeaturedMod game) {
    return switch (game) {
      case AOE -> "Age of Empires";
      case ROR -> "Age of Empires Expansion";
      case AOK -> "Age of Empires II";
      case AOC -> "Age of Empires II - The Conquerors Expansion";
      default -> "Age of Empires Forever (" + game.getTechnicalName().toUpperCase(Locale.ROOT) + ")";
    };
  }

  private Check checkDplayRegistration(KnownFeaturedMod game, Path prefix) {
    Path systemReg = prefix.resolve("system.reg");
    String key = ("\\\\DirectPlay\\\\Applications\\\\" + dplayRegistryName(game) + "]").toUpperCase(Locale.ROOT);
    try (Stream<String> lines = Files.lines(systemReg, StandardCharsets.ISO_8859_1)) {
      boolean found = lines.anyMatch(line -> line.startsWith("[") && line.toUpperCase(Locale.ROOT).contains(key));
      return found
          ? new Check(true, "DirectPlay lobby registration: " + dplayRegistryName(game))
          : new Check(false, "No DirectPlay lobby registration yet (use Register DirectPlay)");
    } catch (IOException | java.io.UncheckedIOException e) {
      return new Check(false, "Cannot read " + systemReg + ": " + e.getMessage());
    }
  }

  // ------------------------------------------------------------------ UI

  private Node row(GameReport report) {
    KnownFeaturedMod game = report.game();
    String name = WineSettingsWindow.gameName(game);
    Label title = new Label(name + "  (" + game.getTechnicalName() + ")");
    title.setStyle("-fx-font-weight: bold; -fx-font-size: 1.15em;");
    HBox header = new HBox(10, title);
    header.setAlignment(Pos.BASELINE_LEFT);

    VBox checks = new VBox(2);
    for (Check check : report.checks()) {
      Label label = new Label((check.ok() ? "✓  " : "✗  ") + check.text());
      label.setWrapText(true);
      label.setStyle(check.ok() ? "-fx-text-fill: #5cb85c;" : "-fx-text-fill: #e0605a;");
      checks.getChildren().add(label);
    }

    String mod = game.getTechnicalName();
    Button launch = new Button("Launch offline");
    launch.setOnAction(e -> launch(mod, name));
    launch.setDisable(report.folder() == null);
    Button register = new Button("Register DirectPlay");
    register.setOnAction(e -> register(mod, name, register));
    register.setDisable(report.folder() == null);
    Button setUp = new Button("Set up…");
    setUp.setOnAction(e -> eventBus.post(new GameDirectoryChooseEvent(mod)));
    Button openFolder = new Button("Open folder");
    openFolder.setDisable(report.folder() == null);
    openFolder.setOnAction(e -> platformService.reveal(report.folder()));
    Button openLog = new Button("Open log");
    openLog.setOnAction(e -> openLog(mod));
    HBox actions = new HBox(8, launch, register, setUp, openFolder, openLog);
    actions.setAlignment(Pos.CENTER_LEFT);

    VBox box = new VBox(6, header, checks, actions);
    box.setStyle("-fx-padding: 10; -fx-border-color: rgba(128,128,128,0.35); -fx-border-radius: 4;");
    return box;
  }

  private void launch(String mod, String displayName) {
    statusLabel.setText("Starting " + displayName + "…");
    CompletableFuture.runAsync(() -> {
      Path logFile = preferencesService.getNewLogFile("modtest_" + mod, 0);
      lastLogs.put(mod, logFile);
      try {
        Process process = totalAnnihilationService.startModTest(mod, logFile);
        JavaFxUtil.runLater(() -> statusLabel.setText(displayName + " started; output goes to " + logFile));
        process.onExit().thenAccept(p -> JavaFxUtil.runLater(
            () -> statusLabel.setText(displayName + " exited with code " + p.exitValue() + " (log: " + logFile + ")")));
      } catch (IOException | RuntimeException e) {
        log.warn("Mod Test: could not start {}", mod, e);
        JavaFxUtil.runLater(() -> statusLabel.setText("Could not start " + displayName + ": " + e.getMessage()));
      }
    });
  }

  private void register(String mod, String displayName, Button button) {
    button.setDisable(true);
    statusLabel.setText("Registering DirectPlay for " + displayName + "…");
    CompletableFuture.supplyAsync(() -> {
      try {
        int exit = totalAnnihilationService.registerDplay(mod);
        sleepForRegistryFlush();
        return "DirectPlay registration for " + displayName + " finished (exit code " + exit + ").";
      } catch (IOException e) {
        return "DirectPlay registration for " + displayName + " failed: " + e.getMessage();
      } catch (InterruptedException e) {
        Thread.currentThread().interrupt();
        return "DirectPlay registration for " + displayName + " was interrupted.";
      }
    }).thenAccept(message -> JavaFxUtil.runLater(() -> {
      button.setDisable(false);
      recheck();
      statusLabel.setText(message);
    }));
  }

  private void openLog(String mod) {
    Path logFile = lastLogs.get(mod);
    if (logFile == null || !Files.exists(logFile)) {
      try (Stream<Path> files = Files.list(preferencesService.getFafLogDirectory())) {
        logFile = files.filter(f -> f.getFileName().toString().startsWith("modtest_" + mod))
            .max((a, b) -> Long.compare(a.toFile().lastModified(), b.toFile().lastModified()))
            .orElse(null);
      } catch (IOException e) {
        logFile = null;
      }
    }
    if (logFile == null) {
      statusLabel.setText("No Mod Test log for " + mod + " yet; it is written when you use Launch offline.");
      return;
    }
    platformService.reveal(logFile);
  }
}
