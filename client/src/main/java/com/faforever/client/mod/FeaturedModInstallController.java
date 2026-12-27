package com.faforever.client.mod;

import com.faforever.client.aoe.disc.DiscGame;
import com.faforever.client.aoe.disc.DiscLanguage;
import com.faforever.client.aoe.disc.DiscInstallTask;
import com.faforever.client.aoe.disc.DiscInstaller;
import com.faforever.client.aoe.disc.DiscLocator;
import com.faforever.client.aoe.disc.GameDisc;
import com.faforever.client.aoe.disc.GamePatch;
import com.faforever.client.aoe.disc.PatchInstallTask;
import com.faforever.client.aoe.disc.PatchInstaller;
import com.faforever.client.aoe.disc.UPatchLanguage;
import com.faforever.client.os.HostLocale;
import com.faforever.client.aoe.disc.SystemIntegration;
import com.faforever.client.fa.WineSupport;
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
import javafx.scene.control.ChoiceDialog;
import javafx.scene.control.ComboBox;
import javafx.scene.control.ContextMenu;
import javafx.scene.control.Label;
import javafx.scene.control.MenuItem;
import javafx.scene.control.TextField;
import javafx.scene.input.MouseEvent;
import javafx.scene.layout.GridPane;
import javafx.scene.layout.HBox;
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
import java.io.IOException;
import java.util.Locale;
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
  public VBox discInstallBox;
  public CheckBox discFullInstallCheckBox;
  public CheckBox discPatchCheckBox;
  public HBox discLanguageBox;
  public ComboBox<UPatchLanguage> discLanguageComboBox;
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

    newInstallParamsGridPane.disableProperty().bind(useExistingCheckBox.selectedProperty());
    discLanguageComboBox.setItems(FXCollections.observableArrayList(UPatchLanguage.values()));
    discLanguageComboBox.setValue(UPatchLanguage.forLocale(HostLocale.get()));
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

    Optional<DiscGame> discGame = DiscGame.fromTechnicalName(fm.getTechnicalName());
    discInstallBox.setVisible(discGame.isPresent());
    discInstallBox.setManaged(discGame.isPresent());
    discStatusLabel.setText("");
    // UPatch HD (Rise of Rome) is the only patch with translations; the other games' text comes from their disc
    boolean upatchFamily = discGame.map(game -> game.getFamily() == DiscGame.AOE).orElse(false);
    discLanguageBox.setVisible(upatchFamily);
    discLanguageBox.setManaged(upatchFamily);
    if (upatchFamily && taPrefs.getInstalledPath() != null) {
      try {
        UPatchLanguage.current(taPrefs.getInstalledPath()).ifPresent(discLanguageComboBox::setValue);
      } catch (IOException e) {
        log.debug("Could not read the UPatch HD language of {}", taPrefs.getInstalledPath(), e);
      }
    }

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
    boolean alreadyInstalled = Files.exists(gameExecutable(Path.of(installPathTextField.getText())));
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
    Optional<GameDisc> picked = chooseDiscLanguage(wanted, found);
    if (picked.isEmpty()) {
      discInstallButton.setDisable(false);
      discStatusLabel.setText("");
      return;
    }
    Optional<Locale> language = DiscLanguage.detect(picked.get());
    if (discLanguageComboBox.getValue() == UPatchLanguage.forLocale(HostLocale.get())) {
      // not changed by the user: UPatch HD in the disc's language
      language.ifPresent(locale -> discLanguageComboBox.setValue(UPatchLanguage.forLocale(locale)));
    }
    List<GameDisc> chosen = new ArrayList<>();
    for (DiscGame game : DiscGame.values()) {
      if (game == wanted) {
        chosen.add(picked.get());
      } else if (game.getFamily() == wanted.getFamily()) {
        // the other game of the family: in the same language, else from the same disc, else any
        List<GameDisc> candidates = found.stream().filter(disc -> disc.game() == game).toList();
        candidates.stream().filter(disc -> language.isPresent()
                && DiscLanguage.detect(disc).map(Locale::getLanguage).equals(language.map(Locale::getLanguage)))
            .findFirst()
            .or(() -> candidates.stream().filter(disc -> sameParent(disc, picked.get())).findFirst())
            .or(() -> candidates.stream().findFirst())
            .ifPresent(chosen::add);
      }
    }
    Path installDir = Path.of(installPathTextField.getText().trim());
    DiscInstaller.Options options = new DiscInstaller.Options(installDir, discFullInstallCheckBox.isSelected(), false);
    SystemIntegration system = discSystem();
    PatchInstaller patchInstaller = new PatchInstaller(system, PATCH_CACHE)
        .withUPatchLanguage(discLanguageComboBox.getValue());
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

  /** Switches an installed Rise of Rome with UPatch HD to the chosen language, without reinstalling. */
  public void onApplyLanguageButton(ActionEvent actionEvent) {
    UPatchLanguage language = discLanguageComboBox.getValue();
    Path gameDir = Path.of(installPathTextField.getText().trim());
    if (language == null) {
      return;
    }
    if (!UPatchLanguage.isInstalled(gameDir)) {
      discStatusLabel.setText(i18n.get("installFromDisc.languageNoUPatch", gameDir));
      return;
    }
    try {
      language.apply(gameDir);
      discStatusLabel.setText(i18n.get("installFromDisc.languageApplied", language.getDisplayName()));
    } catch (IOException e) {
      log.warn("Could not switch UPatch HD to {}", language, e);
      discStatusLabel.setText(i18n.get("installFromDisc.languageFailed", e.getMessage()));
    }
  }

  /**
   * Asks which language to install. Compilation discs and the Internet Archive's international ISOs carry a game in
   * several languages, each in its own folder; the list shows each setup found with its language (asked even when
   * there is only one, so the user sees what will be installed). Preselects the desktop's language. Empty if cancelled.
   */
  private Optional<GameDisc> chooseDiscLanguage(DiscGame wanted, List<GameDisc> found) {
    List<DiscChoice> choices = found.stream()
        .filter(disc -> disc.game() == wanted)
        .map(disc -> new DiscChoice(disc, DiscLanguage.detect(disc)))
        .toList();
    if (choices.isEmpty()) {
      return Optional.empty();
    }
    String host = HostLocale.get().getLanguage();
    DiscChoice preselected = choices.stream()
        .filter(choice -> choice.language().map(Locale::getLanguage).filter(host::equals).isPresent())
        .findFirst().orElse(choices.get(0));
    ChoiceDialog<DiscChoice> dialog = new ChoiceDialog<>(preselected, choices);
    dialog.initOwner(getRoot().getScene().getWindow());
    dialog.setTitle(i18n.get("installFromDisc.label"));
    dialog.setHeaderText(i18n.get("installFromDisc.chooseLanguage", wanted.getDisplayName()));
    dialog.setContentText(i18n.get("installFromDisc.gameLanguage"));
    return dialog.showAndWait().map(DiscChoice::disc);
  }

  private record DiscChoice(GameDisc disc, Optional<Locale> language) {
    @Override
    public String toString() {
      return DiscLanguage.displayName(language) + "  (" + disc.root() + ")";
    }
  }

  private static boolean sameParent(GameDisc a, GameDisc b) {
    return a.root().getParent() != null && a.root().getParent().equals(b.root().getParent())
        || a.root().equals(b.root());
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
    patchInstaller.withUPatchLanguage(discLanguageComboBox.getValue());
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
    Path installFolder = Path.of(installPathTextField.getText());
    Path installExe = gameExecutable(installFolder);
    if (useExistingCheckBox.isSelected() && !validateTotalAExe(installExe)) {
      notificationService.addImmediateWarnNotification("gameChosen.noValidExe", installFolder);
    }
    else if (useExistingCheckBox.isSelected() && !isAgeOfEmpires()
        && !validateRequiredForExistingInstallation(installFolder)) {
      notificationService.addImmediateWarnNotification("gameChosen.missingDlls", installFolder, featuredMod.getDisplayName());
    }
    else if (useExistingCheckBox.isSelected()) {
      preferencesService.setTotalAnnihilation(
          featuredMod.getTechnicalName(), installExe, commandLineTextField.getText(), autoUpdateComboBox.getValue());
      useCavedogEngine();
      stage.hide();
      preferencesService.storeInBackground();
      installedPathFuture.ifPresent(future -> future.complete(installExe));
    }
    else {
      // we'll only set installedExePath once we're sure installation was successful
      TotalAnnihilationPrefs taPrefs = preferencesService.getTotalAnnihilation(featuredMod.getTechnicalName());
      taPrefs.setCommandLineOptions(commandLineTextField.getText());
      taPrefs.setAutoUpdateEnable(autoUpdateComboBox.getValue());
      useCavedogEngine();

      stage.hide();
      modService.downloadAndInstallFeaturedMod(featuredMod, Path.of(originalTaPathTextField.getText()),
          installPackageUrlTextField.getText(), Path.of(installPathTextField.getText()))
          .thenAccept(version -> Platform.runLater(() -> {
            preferencesService.storeInBackground();
            installedPathFuture.ifPresent(future -> future.complete(installExe));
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

  /** Open Annihilation is gone: a game set up here always runs its own exe, even if older prefs chose OA. */
  private void useCavedogEngine() {
    preferencesService.getTotalAnnihilation(featuredMod.getTechnicalName()).setEngine(GameEngine.CAVEDOG);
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
