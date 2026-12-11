package com.faforever.client.mod;

import com.faforever.client.aoe.disc.DiscGame;
import com.faforever.client.aoe.disc.DiscInstallTask;
import com.faforever.client.aoe.disc.DiscInstaller;
import com.faforever.client.aoe.disc.DiscLocator;
import com.faforever.client.aoe.disc.GameDisc;
import com.faforever.client.aoe.disc.GamePatch;
import com.faforever.client.aoe.disc.PatchInstallTask;
import com.faforever.client.aoe.disc.PatchInstaller;
import com.faforever.client.aoe.disc.SystemIntegration;
import com.faforever.client.fa.WineSupport;
import com.faforever.client.fa.oa.OaInstallationService;
import com.faforever.client.fa.oa.OaPolicy;
import com.faforever.client.fa.oa.OaVersion;
import com.faforever.client.fx.Controller;
import com.faforever.client.fx.PlatformService;
import com.faforever.client.game.KnownFeaturedMod;
import com.faforever.client.i18n.I18n;
import com.faforever.client.notification.Action;
import com.faforever.client.notification.Action.Type;
import com.faforever.client.notification.ImmediateNotification;
import com.faforever.client.notification.NotificationService;
import com.faforever.client.notification.Severity;
import com.faforever.client.preferences.AskAlwaysOrNever;
import com.faforever.client.preferences.GameEngine;
import com.faforever.client.preferences.EngineUpdates;
import com.faforever.client.preferences.PreferencesService;
import com.faforever.client.preferences.TotalAnnihilationPrefs;
import com.faforever.client.task.TaskService;
import com.faforever.client.theme.UiService;
import com.faforever.client.ui.StageHolder;
import com.google.gson.Gson;
import javafx.application.Platform;
import javafx.beans.binding.Bindings;
import javafx.beans.property.ObjectProperty;
import javafx.beans.property.SimpleStringProperty;
import javafx.collections.FXCollections;
import javafx.event.ActionEvent;
import javafx.scene.Node;
import javafx.scene.Parent;
import javafx.scene.Scene;
import javafx.scene.control.Button;
import javafx.scene.control.ButtonBar;
import javafx.scene.control.CheckBox;
import javafx.scene.control.ComboBox;
import javafx.scene.control.ContextMenu;
import javafx.scene.control.Label;
import javafx.scene.control.MenuItem;
import javafx.scene.control.RadioButton;
import javafx.scene.control.ToggleGroup;
import javafx.scene.control.TextField;
import javafx.scene.input.MouseEvent;
import javafx.scene.layout.GridPane;
import javafx.scene.layout.Pane;
import javafx.scene.layout.VBox;
import javafx.stage.DirectoryChooser;
import javafx.stage.FileChooser;
import javafx.stage.Modality;
import javafx.stage.Stage;
import javafx.stage.StageStyle;
import javafx.stage.Window;
import javafx.util.StringConverter;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.config.ConfigurableBeanFactory;
import org.springframework.context.annotation.Scope;
import org.springframework.stereotype.Component;

import java.io.File;
import java.nio.file.Files;
import java.nio.file.InvalidPathException;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.concurrent.CancellationException;
import java.util.concurrent.CompletableFuture;
import java.util.regex.Pattern;
import java.util.stream.Stream;

@Component
@Scope(ConfigurableBeanFactory.SCOPE_PROTOTYPE)
@RequiredArgsConstructor
@Slf4j
public class FeaturedModInstallController implements Controller<Node> {

  /** Downloaded patch installers (UPatch HD, AoE II 2.1.2), kept so a reinstall does not download them again. */
  private static final Path PATCH_CACHE = Paths.get(System.getProperty("user.home"), ".aoe-forever", "patches");

  final PreferencesService preferencesService;
  final UiService uiService;
  final ModService modService;
  final NotificationService notificationService;
  final I18n i18n;
  final PlatformService platformService;
  final OaInstallationService oaInstallationService;
  final TaskService taskService;

  public CheckBox useExistingCheckBox;
  public ComboBox<AskAlwaysOrNever> autoUpdateComboBox;
  public Pane featuredModInstallControllerRoot;
  public Label titleLabel;
  public Label descriptionLabel;
  public Label installPathCopyToLabel;
  public Label installPathExistingLabel;
  public GridPane settingsGridPane;
  public TextField originalTaPathTextField;
  public TextField installPackageUrlTextField;
  public TextField installPathTextField;
  public ButtonBar buttonBar;
  public GridPane newInstallParamsGridPane;
  public VBox containerLayout;
  public TextField commandLineTextField;
  public VBox engineBox;
  public VBox oaOptionsBox;
  public ToggleGroup engineToggleGroup;
  public ToggleGroup oaModeToggleGroup;
  public RadioButton cavedogRadioButton;
  public RadioButton oaRadioButton;
  public RadioButton oaManagedRadioButton;
  public RadioButton oaSelfUpdatingRadioButton;
  public RadioButton oaExistingRadioButton;
  public Label oaUpdatesLabel;
  public TextField oaExecutableTextField;
  public Button oaExecutableButton;
  public Label oaStatusLabel;
  public Label oaNoWineLabel;
  public VBox discInstallBox;
  public CheckBox discFullInstallCheckBox;
  public CheckBox discPatchCheckBox;
  public Button discInstallButton;
  public Label discStatusLabel;

  private FeaturedMod featuredMod;
  private Optional<CompletableFuture<Path>> installedPathFuture;
  private Stage stage;

  public Parent getRoot() {
    return featuredModInstallControllerRoot;
  }

  public void initialize() {
    ObjectProperty<Path> otaExeProperty = preferencesService
        .getTotalAnnihilation(KnownFeaturedMod.DEFAULT.getTechnicalName()).getInstalledExePathProperty();

    otaExeProperty.addListener((obs, oldValue, newValue) -> {
        if (newValue != null) {
          originalTaPathTextField.setText(newValue.getParent().toString());
        }
    });
    if (otaExeProperty.get() != null) {
      originalTaPathTextField.setText(otaExeProperty.get().getParent().toString());
    }

    oaOptionsBox.visibleProperty().bind(oaRadioButton.selectedProperty());
    oaOptionsBox.managedProperty().bind(oaRadioButton.selectedProperty());
    oaExecutableTextField.disableProperty().bind(oaExistingRadioButton.selectedProperty().not());
    oaExecutableButton.disableProperty().bind(oaExistingRadioButton.selectedProperty().not());
    oaModeToggleGroup.selectedToggleProperty().addListener((obs, oldValue, newValue) -> updateOaUpdatesLabel());
    oaNoWineLabel.setVisible(com.faforever.client.os.OperatingSystem.isLinux());
    oaNoWineLabel.setManaged(com.faforever.client.os.OperatingSystem.isLinux());
    oaExecutableTextField.textProperty().addListener((obs, oldValue, newValue) -> updateOaStatus());
    oaExistingRadioButton.selectedProperty().addListener((obs, oldValue, newValue) -> updateOaStatus());

    newInstallParamsGridPane.disableProperty().bind(useExistingCheckBox.selectedProperty());
    installPathCopyToLabel.visibleProperty().bind(useExistingCheckBox.selectedProperty().not());
    installPathExistingLabel.visibleProperty().bind(useExistingCheckBox.selectedProperty());

    stage = new Stage(StageStyle.TRANSPARENT);
    stage.initModality(Modality.NONE);
    stage.initOwner(StageHolder.getStage());

    Scene scene = uiService.createScene(getRoot());
    stage.setScene(scene);
    stage.show();
  }

  public void setFeaturedMod(FeaturedMod fm) {
    this.featuredMod = fm;

    titleLabel.setText(i18n.get("installFeaturedMod.title", fm.getDisplayName()));
    descriptionLabel.setText(i18n.get("installFeaturedMod.description", fm.getDisplayName()));
    useExistingCheckBox.setText(i18n.get("installFeaturedMod.useExistingCheckBox", fm.getDisplayName()));
    installPathExistingLabel.setText(i18n.get("installFeaturedMod.installPathExistingLabel", fm.getDisplayName()));
    installPathTextField.promptTextProperty().bind(Bindings.createStringBinding(() -> useExistingCheckBox.isSelected()
        ? i18n.get("installFeaturedMod.installPathTextFieldExisting", fm.getDisplayName())
        : i18n.get("installFeaturedMod.installPathTextField", fm.getDisplayName()),
        useExistingCheckBox.selectedProperty()));

    FeaturedModInstallSpecs specs = fm.getInstallPackage() == null ? null
        : new Gson().fromJson(fm.getInstallPackage(), FeaturedModInstallSpecs.class);
    installPackageUrlTextField.setText(specs == null ? null : specs.getUrl());

    if (isAgeOfEmpires()) {
      // AoE / RoR: there is nothing to download, only the folder of an existing installation to pick
      // (or "Install from CD/DVD..." where that is available).
      useExistingCheckBox.setSelected(true);
      useExistingCheckBox.setDisable(true);
      newInstallParamsGridPane.setVisible(false);
      newInstallParamsGridPane.setManaged(false);
    }

    TotalAnnihilationPrefs taPrefs = preferencesService.getTotalAnnihilation(fm.getTechnicalName());
    configureAutoUpdateOption(taPrefs);
    configureEngineSection(taPrefs);

    Optional<DiscGame> discGame = DiscGame.fromTechnicalName(fm.getTechnicalName());
    discInstallBox.setVisible(discGame.isPresent());
    discInstallBox.setManaged(discGame.isPresent());
    discStatusLabel.setText("");

    if (taPrefs.getInstalledPath() != null) {
      installPathTextField.setText(taPrefs.getInstalledPath().toString());
    }
    else if (discGame.isPresent()) {
      // a base game and its expansion share one folder, as their setups do
      DiscGame family = discGame.get().getFamily();
      Optional<Path> other = preferencesService.getTotalAnnihilationAllMods().stream()
          .filter(prefs -> DiscGame.fromTechnicalName(prefs.getBaseGameName())
              .filter(game -> game.getFamily() == family).isPresent())
          .map(TotalAnnihilationPrefs::getInstalledPath)
          .filter(path -> path != null && Files.isDirectory(path))
          .findFirst();
      installPathTextField.setText(other.orElseGet(() -> discSystem().defaultInstallDir(discGame.get())).toString());
    }
    else {
      preferencesService.getTotalAnnihilationAllMods().stream()
          .map(TotalAnnihilationPrefs::getInstalledPath)
          .filter(path -> path != null && Files.exists(path) &&
              !path.toString().contains("Program Files") &&
              !path.toString().contains("SteamApps"))
          .findAny()
          .ifPresentOrElse(
              path -> installPathTextField.setText(path.getParent().resolve("TAF-" + fm.getDisplayName()).toString()),
              () -> installPathTextField.setText(Paths.get(System.getProperty("user.home"),
                  "games", String.format("TAF-%s", fm.getDisplayName())).toString())
          );

    }
  }

  /** The engine section is only offered for mods the server allows Open Annihilation for. */
  private void configureEngineSection(TotalAnnihilationPrefs taPrefs) {
    boolean supported = OaPolicy.isOaSupported(preferencesService.getClientRemoteConfiguration(),
        featuredMod.getTechnicalName());
    engineBox.setVisible(supported);
    engineBox.setManaged(supported);

    boolean oa = supported && taPrefs.isOpenAnnihilation();
    (oa ? oaRadioButton : cavedogRadioButton).setSelected(true);
    switch (taPrefs.getOaInstallation()) {
      case OWN_INSTALL -> oaExistingRadioButton.setSelected(true);
      case OPEN_ANNIHILATION -> oaSelfUpdatingRadioButton.setSelected(true);
      default -> oaManagedRadioButton.setSelected(true);
    }
    updateOaUpdatesLabel();
    if (taPrefs.getOaExecutablePath() != null) {
      oaExecutableTextField.setText(taPrefs.getOaExecutablePath().toString());
    }
    updateOaStatus();
  }

  /** One line saying who updates the engine under the current choice. */
  private void updateOaUpdatesLabel() {
    String key = oaExistingRadioButton.isSelected() ? "installFeaturedMod.oa.updates.own"
        : oaSelfUpdatingRadioButton.isSelected() ? "installFeaturedMod.oa.updates.oa"
        : "installFeaturedMod.oa.updates.taf";
    oaUpdatesLabel.setText(i18n.get(key));
  }

  /** Shows whether the chosen existing Open Annihilation is a version the server allows. */
  private void updateOaStatus() {
    if (!oaExistingRadioButton.isSelected() || oaExecutableTextField.getText().isBlank()) {
      oaStatusLabel.setText("");
      return;
    }
    Path exe;
    try {
      exe = Path.of(oaExecutableTextField.getText().trim());
    } catch (InvalidPathException e) {
      oaStatusLabel.setText(i18n.get("installFeaturedMod.oa.versionUnknown"));
      return;
    }
    Optional<OaVersion> version = oaInstallationService.detectVersion(exe);
    if (version.isEmpty() || !Files.isRegularFile(exe)) {
      oaStatusLabel.setText(i18n.get("installFeaturedMod.oa.versionUnknown"));
    } else if (OaPolicy.isVersionAllowed(
        OaPolicy.forMod(preferencesService.getClientRemoteConfiguration(), featuredMod.getTechnicalName()).orElse(null),
        version.get())) {
      oaStatusLabel.setText(i18n.get("installFeaturedMod.oa.versionAllowed", version.get().toString()));
    } else {
      oaStatusLabel.setText(i18n.get("installFeaturedMod.oa.versionNotAllowed", version.get().toString()));
    }
  }

  public void setInstalledPathFuture(Optional<CompletableFuture<Path>> future) {
    installedPathFuture = future;
  }

  private boolean isAgeOfEmpires() {
    KnownFeaturedMod known = featuredMod == null ? null : KnownFeaturedMod.fromString(featuredMod.getTechnicalName());
    return known != null && known.isAgeOfEmpires();
  }

  /**
   * The game's executable in {@code folder}, matched case-insensitively (CD installs are upper case, Wine's vary).
   * The Conquerors' age2_x1.exe is also found from the Age of Kings folder, in its age2_x1 subfolder.
   */
  private Path gameExecutable(Path folder) {
    KnownFeaturedMod known = featuredMod == null ? null : KnownFeaturedMod.fromString(featuredMod.getTechnicalName());
    String exeName = known == null ? "TotalA.exe" : known.getExecutableFileName();
    Path found = findIgnoringCase(folder, exeName, true);
    if (found == null && known == KnownFeaturedMod.AOC) {
      Path subfolder = findIgnoringCase(folder, "age2_x1", false);
      found = subfolder == null ? null : findIgnoringCase(subfolder, exeName, true);
    }
    return found != null ? found : folder.resolve(exeName);
  }

  private static Path findIgnoringCase(Path folder, String name, boolean file) {
    File[] files = folder.toFile().listFiles();
    if (files != null) {
      for (File candidate : files) {
        if ((file ? candidate.isFile() : candidate.isDirectory()) && candidate.getName().equalsIgnoreCase(name)) {
          return candidate.toPath();
        }
      }
    }
    return null;
  }

  public void show(Window owner) {
    boolean alreadyInstalled = Files.exists(gameExecutable(Path.of(installPathTextField.getText())))
        || (oaRadioButton.isSelected() && Files.isDirectory(Path.of(installPathTextField.getText()))
        && Files.exists(Path.of(installPathTextField.getText()).resolve("oamod.yaml")));
    boolean validOriginalTaPath = Path.of(originalTaPathTextField.getText()).resolve("TotalA.exe").toFile().exists();
    useExistingCheckBox.setSelected(alreadyInstalled);
    if (!validOriginalTaPath && !alreadyInstalled) {
      originalTaPathTextField.requestFocus();
    }
    else if (!alreadyInstalled) {
      installPathTextField.requestFocus();
    }

    stage.show();
  }

  private void configureAutoUpdateOption(TotalAnnihilationPrefs preferences) {
    if (autoUpdateComboBox.getItems().isEmpty()) {
      autoUpdateComboBox.setItems(FXCollections.observableArrayList(AskAlwaysOrNever.values()));
      autoUpdateComboBox.setConverter(new StringConverter<>() {
        @Override
        public String toString(AskAlwaysOrNever option) {
          return i18n.get(option.getI18nKey());
        }

        @Override
        public AskAlwaysOrNever fromString(String s) {
          throw new UnsupportedOperationException("Not needed");
        }
      });
    }
    autoUpdateComboBox.setValue(preferences.getAutoUpdateEnable());
  }

  private SystemIntegration discSystem() {
    return SystemIntegration.forThisSystem(WineSupport.wineBinary());
  }

  /** Looks for the game's disc on mounted drives, else lets the user point at it, then installs from it. */
  public void onInstallFromDiscButton(ActionEvent actionEvent) {
    DiscGame wanted = DiscGame.fromTechnicalName(featuredMod.getTechnicalName()).orElseThrow();
    discInstallButton.setDisable(true);
    discStatusLabel.setText(i18n.get("installFromDisc.searching"));
    CompletableFuture.supplyAsync(DiscLocator::findDiscs).whenComplete((found, error) -> Platform.runLater(() -> {
      List<GameDisc> discs = found == null ? List.of() : found;
      if (discs.stream().noneMatch(disc -> disc.game() == wanted)) {
        DirectoryChooser chooser = new DirectoryChooser();
        chooser.setTitle(i18n.get("installFromDisc.chooseDisc", wanted.getDisplayName()));
        File chosen = chooser.showDialog(getRoot().getScene().getWindow());
        discs = chosen == null ? List.of() : DiscLocator.findDiscs(List.of(chosen.toPath()));
      }
      if (discs.stream().noneMatch(disc -> disc.game() == wanted)) {
        discInstallButton.setDisable(false);
        discStatusLabel.setText(i18n.get("installFromDisc.notFound", wanted.getDisplayName()));
        return;
      }
      installFromDiscs(wanted, discs);
    }));
  }

  /**
   * Installs the wanted game, plus the other game of its family when it is on the discs found: an expansion needs
   * its base game in the same folder, and the lobby plays both. Then applies the community patches.
   */
  private void installFromDiscs(DiscGame wanted, List<GameDisc> found) {
    List<GameDisc> chosen = new ArrayList<>();
    for (DiscGame game : DiscGame.values()) {
      if (game.getFamily() == wanted.getFamily()) {
        found.stream().filter(disc -> disc.game() == game).findFirst().ifPresent(chosen::add);
      }
    }
    Path installDir = Path.of(installPathTextField.getText().trim());
    DiscInstaller.Options options = new DiscInstaller.Options(installDir, discFullInstallCheckBox.isSelected(), false);
    SystemIntegration system = discSystem();
    PatchInstaller patchInstaller = new PatchInstaller(system, PATCH_CACHE);
    DiscInstallTask task = new DiscInstallTask(new DiscInstaller(system), patchInstaller, chosen, options,
        discPatchCheckBox.isSelected(), i18n.get("installFromDisc.taskTitle", wanted.getDisplayName()));
    discStatusLabel.textProperty().bind(task.messageProperty());
    taskService.submitTask(task).getFuture().whenComplete((result, error) -> Platform.runLater(() -> {
      discStatusLabel.textProperty().unbind();
      discInstallButton.setDisable(false);
      if (error != null) {
        Throwable cause = error instanceof java.util.concurrent.CompletionException && error.getCause() != null
            ? error.getCause() : error;
        log.warn("Installing from disc failed", cause);
        discStatusLabel.setText(cause.getMessage());
        notificationService.addImmediateWarnNotification("installFromDisc.failed", cause.getMessage());
        return;
      }
      DiscInstaller.Report report = result.report();
      report.executables().forEach((game, exe) -> {
        TotalAnnihilationPrefs prefs = preferencesService.getTotalAnnihilation(game.getTechnicalName());
        preferencesService.setTotalAnnihilation(game.getTechnicalName(), exe,
            java.util.Objects.requireNonNullElse(
                game == wanted ? commandLineTextField.getText() : prefs.getCommandLineOptions(), ""),
            game == wanted ? autoUpdateComboBox.getValue() : prefs.getAutoUpdateEnable());
      });
      preferencesService.storeInBackground();

      List<String> notes = new ArrayList<>(report.warnings());
      if (!report.missingOptionalFiles().isEmpty()) {
        notes.add(i18n.get("installFromDisc.missingOptional", report.missingOptionalFiles().size()));
      }
      result.patchesApplied().forEach(patch -> notes.add(i18n.get("installFromDisc.patchApplied", patch.name())));
      result.patchFailures().forEach((patch, reason) -> applyPatchFromFile(patchInstaller, patch, reason, installDir));
      String games = report.executables().keySet().stream().map(DiscGame::getDisplayName)
          .collect(java.util.stream.Collectors.joining(", "));
      notificationService.addImmediateInfoNotification("installFromDisc.doneTitle", "installFromDisc.done", games,
          installDir, notes.isEmpty() ? "" : "\n\n" + String.join("\n", notes));

      Path exe = report.executables().get(wanted);
      if (exe != null) {
        stage.hide();
        installedPathFuture.ifPresent(future -> future.complete(exe));
      }
    }));
  }

  /** A patch download failed (e.g. its mirror link expired): let the user pick a copy they downloaded. */
  private void applyPatchFromFile(PatchInstaller patchInstaller, GamePatch patch, String reason, Path installDir) {
    log.warn("Applying {} failed: {}", patch.name(), reason);
    notificationService.addImmediateWarnNotification("installFromDisc.patchFailed", patch.name(), reason,
        patch.fileName());
    FileChooser chooser = new FileChooser();
    chooser.setTitle(i18n.get("installFromDisc.patchChoose", patch.name()));
    chooser.getExtensionFilters().add(new FileChooser.ExtensionFilter(patch.name(), "*.exe", "*.zip"));
    File chosen = chooser.showOpenDialog(getRoot().getScene().getWindow());
    if (chosen == null) {
      return;
    }
    taskService.submitTask(new PatchInstallTask(patchInstaller, patch, chosen.toPath(), installDir)).getFuture()
        .whenComplete((ignored, error) -> Platform.runLater(() -> {
          if (error != null) {
            Throwable cause = error.getCause() != null ? error.getCause() : error;
            notificationService.addImmediateWarnNotification("installFromDisc.patchFailed", patch.name(),
                cause.getMessage(), patch.fileName());
          } else {
            notificationService.addImmediateInfoNotification("installFromDisc.doneTitle",
                "installFromDisc.patchApplied", patch.name());
          }
        }));
  }

  public void onCancelButton(ActionEvent actionEvent)  {
    getRoot().getScene().getWindow().hide();
    installedPathFuture.ifPresent(pathCompletableFuture -> pathCompletableFuture.completeExceptionally(
        new CancellationException("User cancelled")));
  }

  private boolean validateTotalAExe(Path installExe) {
    return Files.exists(installExe);
  }

  private final String[] requiredFilesForExistingInstallation = { ".playx\\.dll", ".draw\\.dll", ".musi\\.dll" };
  private boolean validateRequiredForExistingInstallation(Path installFolder) {
    final File[] files = installFolder.toFile().listFiles();
    for (String requiredFile:  requiredFilesForExistingInstallation) {
      if (Stream.of(files)
          .filter(file -> Pattern.compile(requiredFile, Pattern.CASE_INSENSITIVE).matcher(file.getName()).find())
          .findAny().isEmpty()) {
        return false;
      }
    }
    return true;
  }

  public void onConfirmButton(ActionEvent actionEvent) {
    boolean openAnnihilation = engineBox.isVisible() && oaRadioButton.isSelected();
    Path installFolder = Path.of(installPathTextField.getText());
    Path installExe = gameExecutable(installFolder);
    if (openAnnihilation && oaExistingRadioButton.isSelected() && !isExistingOaAllowed()) {
      notificationService.addImmediateWarnNotification("installFeaturedMod.oa.exeNotAllowed",
          oaExecutableTextField.getText());
    }
    else if (useExistingCheckBox.isSelected() && openAnnihilation && !Files.isDirectory(installFolder)) {
      // Open Annihilation reads the HPIs and needs no TotalA.exe; the folder only has to exist
      notificationService.addImmediateWarnNotification("gameChosen.noValidExe", installFolder);
    }
    else if (useExistingCheckBox.isSelected() && !openAnnihilation && !validateTotalAExe(installExe)) {
      notificationService.addImmediateWarnNotification("gameChosen.noValidExe", installFolder);
    }
    else if (useExistingCheckBox.isSelected() && !openAnnihilation && !isAgeOfEmpires()
        && !validateRequiredForExistingInstallation(installFolder)) {
      notificationService.addImmediateWarnNotification("gameChosen.missingDlls", installFolder, featuredMod.getDisplayName());
    }
    else if (useExistingCheckBox.isSelected()) {
      preferencesService.setTotalAnnihilation(
          featuredMod.getTechnicalName(), installExe, commandLineTextField.getText(), autoUpdateComboBox.getValue());
      applyEnginePreferences(openAnnihilation);
      stage.hide();
      preferencesService.storeInBackground();
      prepareEngine(openAnnihilation).thenAccept(ok -> {
        if (ok) {
          installedPathFuture.ifPresent(future -> future.complete(installExe));
        }
      });
    }
    else {
      // we'll only set installedExePath once we're sure installation was successful
      TotalAnnihilationPrefs taPrefs = preferencesService.getTotalAnnihilation(featuredMod.getTechnicalName());
      taPrefs.setCommandLineOptions(commandLineTextField.getText());
      taPrefs.setAutoUpdateEnable(autoUpdateComboBox.getValue());
      applyEnginePreferences(openAnnihilation);

      stage.hide();
      modService.downloadAndInstallFeaturedMod(featuredMod, Path.of(originalTaPathTextField.getText()),
          installPackageUrlTextField.getText(), Path.of(installPathTextField.getText()))
          .thenCompose(version -> prepareEngine(openAnnihilation))
          .thenAccept((ok) -> Platform.runLater(() -> {
            preferencesService.storeInBackground();
            if (ok) {
              installedPathFuture.ifPresent(future -> future.complete(installExe));
            }
          }))
          .exceptionally(e -> {
            log.error("exception installing mod: {}", e.getMessage());
            notificationService.addNotification(new ImmediateNotification(
                i18n.get("installFeaturedMod.error", featuredMod.getDisplayName()),
                e.getCause().getMessage(),
                Severity.ERROR, List.of(new Action(
                    i18n.get("dismiss"), Type.OK_DONE, (a) -> Platform.runLater(
                        () -> stage.show())))));
            return null;
          });
    }
  }

  private boolean isExistingOaAllowed() {
    Path exe;
    try {
      exe = Path.of(oaExecutableTextField.getText().trim());
    } catch (InvalidPathException e) {
      return false;
    }
    return Files.isRegularFile(exe) && oaInstallationService.detectVersion(exe)
        .map(version -> OaPolicy.isVersionAllowed(OaPolicy.forMod(preferencesService.getClientRemoteConfiguration(),
            featuredMod.getTechnicalName()).orElse(null), version))
        .orElse(false);
  }

  private void applyEnginePreferences(boolean openAnnihilation) {
    TotalAnnihilationPrefs taPrefs = preferencesService.getTotalAnnihilation(featuredMod.getTechnicalName());
    taPrefs.setEngine(openAnnihilation ? GameEngine.OPEN_ANNIHILATION : GameEngine.CAVEDOG);
    if (openAnnihilation) {
      boolean existing = oaExistingRadioButton.isSelected();
      taPrefs.setOaInstallation(existing ? EngineUpdates.OWN_INSTALL
          : oaSelfUpdatingRadioButton.isSelected() ? EngineUpdates.OPEN_ANNIHILATION : EngineUpdates.TAF);
      taPrefs.setOaExecutablePath(existing ? Path.of(oaExecutableTextField.getText().trim()) : null);
    }
  }

  /**
   * Gets Open Annihilation ready (the pinned download for TAF-managed installs) before the dialog
   * reports success, so the first launch does not stall on it. Cavedog needs nothing.
   *
   * @return completes with false if the engine could not be prepared; the user has been told
   */
  private CompletableFuture<Boolean> prepareEngine(boolean openAnnihilation) {
    if (!openAnnihilation) {
      return CompletableFuture.completedFuture(true);
    }
    notificationService.addNotification(new com.faforever.client.notification.TransientNotification(
        featuredMod.getDisplayName(), i18n.get("installFeaturedMod.oa.downloading")));
    return oaInstallationService.ensureExecutable(featuredMod.getTechnicalName())
        .handle((exe, throwable) -> {
          if (throwable == null) {
            return true;
          }
          Throwable cause = throwable.getCause() == null ? throwable : throwable.getCause();
          log.warn("Could not prepare Open Annihilation", cause);
          Platform.runLater(() -> {
            notificationService.addImmediateWarnNotification("installFeaturedMod.oa.error", cause.getMessage());
            stage.show();
          });
          return false;
        });
  }

  public void onOaExecutableButton(ActionEvent actionEvent) {
    FileChooser chooser = new FileChooser();
    chooser.setTitle(i18n.get("installFeaturedMod.oa.exePrompt"));
    try {
      Path current = Path.of(oaExecutableTextField.getText().trim());
      if (current.getParent() != null && Files.isDirectory(current.getParent())) {
        chooser.setInitialDirectory(current.getParent().toFile());
      }
    }
    catch (InvalidPathException ignored) { }

    File result = chooser.showOpenDialog(getRoot().getScene().getWindow());
    if (result != null) {
      oaExecutableTextField.setText(result.toString());
    }
  }

  public void onInstallPathButton(ActionEvent actionEvent) {
    DirectoryChooser chooser = new DirectoryChooser();
    chooser.setTitle(i18n.get("installFeaturedMod.installPathTextField"));
    try {
      if (!installPathTextField.getText().isEmpty() && Files.exists(Path.of(installPathTextField.getText()))) {
        chooser.setInitialDirectory(Path.of(installPathTextField.getText()).toFile());
      }
    }
    catch (InvalidPathException ignored) { }
    File result = chooser.showDialog(getRoot().getScene().getWindow());

    if (result != null) {
      installPathTextField.setText(result.toString());
    }
  }

  public void onInstallPackageUrlButton(ActionEvent actionEvent) {
    FileChooser chooser = new FileChooser();
    chooser.setTitle(i18n.get("installFeaturedMod.installPackageUrlTextField"));
    try {
      if (!installPackageUrlTextField.getText().isEmpty() && Files.exists(Path.of(installPackageUrlTextField.getText()))) {
        chooser.setInitialDirectory(Path.of(installPackageUrlTextField.getText()).toFile());
      }
    }
    catch (InvalidPathException ignored) { }

    File result = chooser.showOpenDialog(getRoot().getScene().getWindow());

    if (result != null) {
      installPackageUrlTextField.setText(result.toString());
    }
  }

  public void onOriginalTaPathButton(ActionEvent actionEvent) {
    DirectoryChooser chooser = new DirectoryChooser();
    if (Path.of(originalTaPathTextField.getText()).toFile().exists()) {
      chooser.setInitialDirectory(Path.of(originalTaPathTextField.getText()).toFile());
    }
    chooser.setTitle(i18n.get("installFeaturedMod.originalTaPathTextField"));
    File result = chooser.showDialog(getRoot().getScene().getWindow());

    if (result != null) {
      originalTaPathTextField.setText(result.toString());
    }
  }

  public void openContextMenu(MouseEvent event) {
    ContextMenu contextMenu = new ContextMenu();
    contextMenu.getItems().add(new MenuItem(i18n.get("installFeaturedMod.visitModWebsite")));
    contextMenu.getItems().get(0).setOnAction(e -> visitModWebpage());

    contextMenu.getItems().add(new MenuItem(i18n.get("installFeaturedMod.visitTaOnGog")));
    contextMenu.getItems().get(1).setOnAction(e -> visitTaOnGog());

    contextMenu.getItems().add(new MenuItem(i18n.get("installFeaturedMod.visitTaOnSteam")));
    contextMenu.getItems().get(2).setOnAction(e -> visitTaOnSteam());

    if (!installPathTextField.getText().isEmpty() && Files.isDirectory(Path.of(installPathTextField.getText()))) {
      contextMenu.getItems().add(new MenuItem(i18n.get("installFeaturedMod.openInstallPath")));
      contextMenu.getItems().get(3).setOnAction(e -> openInstallPath());
    }

    contextMenu.show(this.getRoot().getScene().getWindow(), event.getScreenX(), event.getScreenY());
  }

  public void visitTaOnGog() {
    platformService.showDocument("https://www.gog.com/game/total_anihilation_commander_pack");
  }

  public void visitTaOnSteam() {
    platformService.showDocument("https://store.steampowered.com/app/298030/Total_Annihilation");
  }

  public void visitModWebpage() {
    if (featuredMod.getWebsite() != null && !featuredMod.getWebsite().isEmpty()) {
      platformService.showDocument(featuredMod.getWebsite());
    }
  }

  public void openInstallPath() {
    platformService.reveal(Path.of(installPathTextField.getText()));
  }
}
