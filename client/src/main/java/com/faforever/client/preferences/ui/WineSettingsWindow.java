package com.faforever.client.preferences.ui;

import com.faforever.client.fa.WineGameSettings;
import com.faforever.client.fa.WineGameSettings.Sync;
import com.faforever.client.fa.WinePrefixSetup;
import com.faforever.client.fa.WineSupport;
import com.faforever.client.game.KnownFeaturedMod;
import com.faforever.client.os.OperatingSystem;
import javafx.application.Platform;
import javafx.geometry.Insets;
import javafx.scene.Scene;
import javafx.scene.control.Button;
import javafx.scene.control.CheckBox;
import javafx.scene.control.ComboBox;
import javafx.scene.control.Label;
import javafx.scene.control.Tab;
import javafx.scene.control.TabPane;
import javafx.scene.control.TextArea;
import javafx.scene.control.Tooltip;
import javafx.scene.layout.GridPane;
import javafx.scene.layout.HBox;
import javafx.scene.layout.Priority;
import javafx.scene.layout.VBox;
import javafx.stage.Stage;
import javafx.stage.Window;
import lombok.extern.slf4j.Slf4j;

import java.io.IOException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;

/**
 * Settings > Wine settings: the Wine the client uses, setting up its prefix (DirectPlay), and per-game settings
 * for Age of Empires, The Rise of Rome, Age of Empires II and The Conquerors ({@link WineGameSettings}).
 * After taf-arm64's Wine settings window for TA Forever.
 */
@Slf4j
public final class WineSettingsWindow {

  record Choice(String value, String label) {
    @Override
    public String toString() {
      return label;
    }
  }

  static final List<Choice> WINDOWS_VERSIONS = List.of(new Choice("", "Prefix default"),
      new Choice("win98", "Windows 98"), new Choice("winxp", "Windows XP"), new Choice("win7", "Windows 7"),
      new Choice("win10", "Windows 10"));
  static final List<Choice> RENDERERS = List.of(new Choice("", "Default (OpenGL)"), new Choice("gl", "OpenGL"),
      new Choice("gdi", "GDI (software)"), new Choice("vulkan", "Vulkan"));
  static final List<Choice> SYNCS = List.of(new Choice("NONE", "Off"), new Choice("ESYNC", "esync"),
      new Choice("MSYNC", "msync (macOS)"));
  static final List<String> DESKTOP_SIZES = List.of("640x480", "800x600", "1024x768", "1280x720", "1280x1024",
      "1600x900", "1600x1200", "1920x1080", "2560x1440");

  private final Stage stage = new Stage();
  private final TextArea output = new TextArea();
  private final Label status = new Label();
  private final Map<KnownFeaturedMod, GameControls> games = new LinkedHashMap<>();
  private final List<Button> actionButtons = new ArrayList<>();

  public WineSettingsWindow(Window owner) {
    stage.initOwner(owner);
    stage.setTitle("Wine settings");

    TabPane tabs = new TabPane();
    tabs.setTabClosingPolicy(TabPane.TabClosingPolicy.UNAVAILABLE);
    tabs.getTabs().add(new Tab("Wine", wineTab()));
    tabs.getTabs().add(new Tab("Winetricks", winetricksTab()));
    for (KnownFeaturedMod game : List.of(KnownFeaturedMod.AOE, KnownFeaturedMod.ROR, KnownFeaturedMod.AOK, KnownFeaturedMod.AOC)) {
      GameControls controls = new GameControls(game);
      games.put(game, controls);
      tabs.getTabs().add(new Tab(gameName(game), controls.pane));
    }

    Button save = new Button("Save");
    save.setDefaultButton(true);
    save.setOnAction(event -> onSave());
    Button close = new Button("Close");
    close.setCancelButton(true);
    close.setOnAction(event -> stage.close());
    actionButtons.add(save);
    HBox buttons = new HBox(10, status, save, close);
    HBox.setHgrow(status, Priority.ALWAYS);
    status.setMaxWidth(Double.MAX_VALUE);

    output.setEditable(false);
    output.setPrefRowCount(8);
    output.setWrapText(true);

    VBox root = new VBox(10, tabs, new Label("Output"), output, buttons);
    root.setPadding(new Insets(12));
    VBox.setVgrow(tabs, Priority.ALWAYS);
    stage.setScene(new Scene(root, 640, 620));
  }

  public void show() {
    stage.show();
    stage.toFront();
  }

  public static String gameName(KnownFeaturedMod game) {
    return switch (game) {
      case AOE -> "Age of Empires";
      case ROR -> "The Rise of Rome";
      case AOK -> "Age of Empires II";
      case AOC -> "The Conquerors";
      default -> game.getTechnicalName();
    };
  }

  private VBox wineTab() {
    GridPane grid = new GridPane();
    grid.setHgap(10);
    grid.setVgap(8);
    Label wine = new Label();
    Label prefix = new Label();
    Label directPlay = new Label();
    Label dotNet = new Label();
    wine.setWrapText(true);
    prefix.setWrapText(true);
    grid.addRow(0, new Label("Wine"), wine);
    grid.addRow(1, new Label("Prefix"), prefix);
    grid.addRow(2, new Label("DirectPlay"), directPlay);
    grid.addRow(3, new Label(".NET"), dotNet);
    Runnable refresh = () -> {
      WineSupport.reload();
      wine.setText(WineSupport.wineBinary() + (WineSupport.usesBundledWine() ? "\n(bundled: AoE Wine CX)" : ""));
      prefix.setText(WinePrefixSetup.prefix().toString());
      directPlay.setText(WinePrefixSetup.hasNativeDirectPlay(WinePrefixSetup.prefix())
          ? "Microsoft's DirectPlay is installed" : "Not installed (needed to host and join)");
      dotNet.setText(WinePrefixSetup.hasDotNetFramework(WinePrefixSetup.prefix())
          ? ".NET Framework 4.x is installed" : "Not installed (UPatch HD needs .NET 4.8)");
    };
    refresh.run();

    Button setUp = new Button("Set up prefix, DirectPlay and .NET");
    setUp.setTooltip(new Tooltip("Creates the prefix if needed and installs DirectPlay and .NET Framework 4.8 (for UPatch HD) with winetricks."));
    setUp.setOnAction(event -> runInBackground("Setting up Wine ...", () -> {
      boolean ok = WinePrefixSetup.setUp(this::print);
      return ok ? "Wine is set up." : "Wine setup did not finish; see the output.";
    }, refresh));
    Button winecfg = new Button("Open winecfg");
    winecfg.setOnAction(event -> runInBackground("winecfg is open ...", () -> {
      ProcessBuilder builder = new ProcessBuilder(WineSupport.wineBinary(), "winecfg");
      WineSupport.configure(builder);
      int exit = builder.start().waitFor();
      return "winecfg closed (exit " + exit + ").";
    }, refresh));
    actionButtons.add(setUp);
    actionButtons.add(winecfg);

    Label help = new Label("The wine and prefix are chosen in " + WineSupport.configFile()
        + " (wine=, prefix=). Unless you set one, the client creates its own prefix: "
        + WineSupport.BUNDLED_PREFIX + " with the wine bundled in AoE Forever.app (CodeWeavers' open-source "
        + "CrossOver wine), " + WineSupport.SYSTEM_WINE_PREFIX + " with any other wine. Install the games into the prefix the client uses.");
    help.setWrapText(true);
    VBox box = new VBox(12, grid, new HBox(10, setUp, winecfg), help);
    box.setPadding(new Insets(12));
    return box;
  }

  /** Common winetricks verbs for these games, with what each is for. */
  static final List<Choice> WINETRICKS_VERBS = List.of(
      new Choice("directplay", "directplay: Microsoft DirectPlay (needed to host and join)"),
      new Choice("dotnet48", "dotnet48: Microsoft .NET Framework 4.8 (UPatch HD needs it; part of prefix setup)"),
      new Choice("dsound", "dsound: Microsoft DirectSound (if game sound stutters or is missing)"),
      new Choice("ddraw", "ddraw: Microsoft DirectDraw (if Wine's DirectDraw draws wrong)"),
      new Choice("quartz", "quartz: DirectShow (in-game videos)"),
      new Choice("amstream", "amstream: DirectShow streaming (some video players)"),
      new Choice("devenum", "devenum: DirectShow device enumerator"),
      new Choice("d3dx9", "d3dx9: Direct3D 9 helper DLLs"),
      new Choice("vcrun6", "vcrun6: Visual C++ 6 runtime"),
      new Choice("mfc42", "mfc42: MFC 4.2 runtime (old setups and tools)"),
      new Choice("vb6run", "vb6run: Visual Basic 6 runtime (old patches and tools)"),
      new Choice("corefonts", "corefonts: Microsoft core fonts"),
      new Choice("dxvk", "dxvk: Direct3D 9-11 over Vulkan (not for DirectDraw games)"));

  /**
   * Settings > Wine settings > Winetricks: install verbs into the client's prefix with the client's wine. winetricks'
   * own GUI needs zenity or kdialog, which macOS lacks, so this tab is the GUI on both Apple Silicon and Intel Macs.
   */
  private VBox winetricksTab() {
    VBox verbs = new VBox(6);
    List<CheckBox> boxes = new ArrayList<>();
    for (Choice verb : WINETRICKS_VERBS) {
      CheckBox box = new CheckBox(verb.label());
      box.setUserData(verb.value());
      boxes.add(box);
      verbs.getChildren().add(box);
    }
    javafx.scene.control.TextField other = new javafx.scene.control.TextField();
    other.setPromptText("Other verbs, separated by spaces (e.g. vcrun2005 xact)");
    CheckBox force = new CheckBox("Reinstall even if already installed (--force)");

    Button install = new Button("Install selected");
    install.setOnAction(event -> {
      List<String> chosen = new ArrayList<>();
      boxes.stream().filter(CheckBox::isSelected).forEach(box -> chosen.add((String) box.getUserData()));
      for (String verb : other.getText().trim().split("\\s+")) {
        if (verb.matches("[A-Za-z0-9_.=-]+")) {
          chosen.add(verb);
        }
      }
      if (chosen.isEmpty()) {
        status.setText("Choose at least one verb.");
        return;
      }
      List<String> args = new ArrayList<>(List.of("-q", "--unattended"));
      if (force.isSelected()) {
        args.add("--force");
      }
      args.addAll(chosen);
      runInBackground("winetricks " + String.join(" ", chosen) + " ...", () -> {
        int exit = WinePrefixSetup.winetricks(args, this::print);
        return exit == 0 ? "winetricks finished." : "winetricks failed (exit " + exit + "); see the output.";
      }, () -> boxes.forEach(box -> box.setSelected(false)));
    });
    Button installed = new Button("Show installed");
    installed.setOnAction(event -> runInBackground("Listing installed winetricks verbs ...", () -> {
      int exit = WinePrefixSetup.winetricks(List.of("list-installed"), this::print);
      return exit == 0 ? "Listed the installed verbs." : "winetricks failed (exit " + exit + ").";
    }, () -> { }));
    actionButtons.add(install);
    actionButtons.add(installed);

    Label help = new Label("Installs into " + WinePrefixSetup.prefix() + " with "
        + WineSupport.winetricks().map(Object::toString).orElse("winetricks (not found: brew install winetricks)")
        + ". Downloads happen the first time a verb is installed.");
    help.setWrapText(true);
    javafx.scene.control.ScrollPane scroll = new javafx.scene.control.ScrollPane(verbs);
    scroll.setFitToWidth(true);
    scroll.setPrefViewportHeight(240);
    VBox box = new VBox(10, help, scroll, other, force, new HBox(10, install, installed));
    box.setPadding(new Insets(12));
    VBox.setVgrow(scroll, Priority.ALWAYS);
    return box;
  }

  private void onSave() {
    Map<KnownFeaturedMod, WineGameSettings> toApply = new LinkedHashMap<>();
    try {
      for (Map.Entry<KnownFeaturedMod, GameControls> entry : games.entrySet()) {
        WineGameSettings settings = entry.getValue().read();
        settings.save(entry.getKey());
        toApply.put(entry.getKey(), settings);
      }
    } catch (IOException e) {
      status.setText("Could not save: " + e.getMessage());
      return;
    }
    runInBackground("Saved. Writing the per-game settings into the prefix ...", () -> {
      if (!WinePrefixSetup.prefix().resolve("system.reg").toFile().isFile() && !WinePrefixSetup.setUp(this::print)) {
        return "Saved, but the prefix could not be set up; see the output.";
      }
      for (Map.Entry<KnownFeaturedMod, WineGameSettings> entry : toApply.entrySet()) {
        WinePrefixSetup.applyGameSettings(entry.getKey(), entry.getValue(), this::print);
      }
      return "Saved. Launch settings apply from the next game.";
    }, () -> { });
  }

  interface Work {
    String run() throws Exception;
  }

  private void runInBackground(String startMessage, Work work, Runnable after) {
    status.setText(startMessage);
    actionButtons.forEach(button -> button.setDisable(true));
    Thread thread = new Thread(() -> {
      String message;
      try {
        message = work.run();
      } catch (Exception e) {
        log.warn("Wine settings: {}", startMessage, e);
        message = "Failed: " + e.getMessage();
      }
      String finalMessage = message;
      Platform.runLater(() -> {
        status.setText(finalMessage);
        actionButtons.forEach(button -> button.setDisable(false));
        after.run();
      });
    }, "wine-settings");
    thread.setDaemon(true);
    thread.start();
  }

  private void print(String line) {
    Platform.runLater(() -> output.appendText(line + "\n"));
  }

  /** One game's tab. */
  private static final class GameControls {
    final GridPane pane = new GridPane();
    final CheckBox largeAddressAware = new CheckBox("Large address aware (more than 2 GB; needed at 4K)");
    final ComboBox<Choice> windowsVersion = new ComboBox<>();
    final CheckBox virtualDesktop = new CheckBox("Run in a virtual desktop (a window) of");
    final ComboBox<String> desktopSize = new ComboBox<>();
    final ComboBox<Choice> renderer = new ComboBox<>();
    final ComboBox<Choice> sync = new ComboBox<>();
    final CheckBox captureDisplays = new CheckBox("Full screen takes over the display (changes its resolution)");
    final CheckBox metalHud = new CheckBox("Metal performance HUD");

    GameControls(KnownFeaturedMod game) {
      WineGameSettings settings = WineGameSettings.load(game);
      pane.setHgap(10);
      pane.setVgap(10);
      pane.setPadding(new Insets(12));

      windowsVersion.getItems().setAll(WINDOWS_VERSIONS);
      renderer.getItems().setAll(RENDERERS);
      sync.getItems().setAll(SYNCS);
      desktopSize.getItems().setAll(DESKTOP_SIZES);
      desktopSize.setEditable(true);

      largeAddressAware.setSelected(settings.largeAddressAware());
      select(windowsVersion, settings.windowsVersion());
      virtualDesktop.setSelected(settings.virtualDesktop());
      desktopSize.setValue(settings.desktopSize());
      desktopSize.disableProperty().bind(virtualDesktop.selectedProperty().not());
      select(renderer, settings.renderer());
      select(sync, settings.sync().name());
      captureDisplays.setSelected(settings.captureDisplays());
      metalHud.setSelected(settings.metalHud());
      boolean mac = OperatingSystem.isMacOSX();
      captureDisplays.setVisible(mac);
      captureDisplays.setManaged(mac);
      metalHud.setVisible(mac);
      metalHud.setManaged(mac);

      Label about = new Label("Settings for " + gameName(game) + " (" + game.getExecutableFileName()
          + "). Windows version, virtual desktop, renderer and full screen are written into the prefix for this "
          + "game only when you save; the others apply each time you play it.");
      about.setWrapText(true);
      int row = 0;
      pane.add(about, 0, row++, 2, 1);
      pane.add(largeAddressAware, 0, row++, 2, 1);
      pane.addRow(row++, new Label("Windows version"), windowsVersion);
      pane.addRow(row++, virtualDesktop, desktopSize);
      pane.addRow(row++, new Label("DirectDraw renderer"), renderer);
      pane.addRow(row++, new Label("Synchronization"), sync);
      pane.add(captureDisplays, 0, row++, 2, 1);
      pane.add(metalHud, 0, row, 2, 1);
    }

    WineGameSettings read() {
      return new WineGameSettings(largeAddressAware.isSelected(), value(windowsVersion), virtualDesktop.isSelected(),
          desktopSize.getEditor().getText() == null || desktopSize.getEditor().getText().isBlank()
              ? desktopSize.getValue() : desktopSize.getEditor().getText(),
          value(renderer), Sync.valueOf(value(sync).isEmpty() ? "NONE" : value(sync)), captureDisplays.isSelected(),
          metalHud.isSelected());
    }

    private static void select(ComboBox<Choice> box, String value) {
      box.getItems().stream().filter(choice -> Objects.equals(choice.value(), value)).findFirst()
          .ifPresentOrElse(box::setValue, () -> box.setValue(box.getItems().get(0)));
    }

    private static String value(ComboBox<Choice> box) {
      return box.getValue() == null ? "" : box.getValue().value();
    }
  }
}
