import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
  let monitor = Monitor()
  var window: NSWindow!
  var item: NSStatusItem!
  func applicationDidFinishLaunching(_ notification: Notification) {
    monitor.start()
    monitor.menuChanged = { [weak self] in self?.configureMenu() }
    configureMenu()
    configureWindow()
    configureStatusItem()
    show()
  }

  private func configureMenu() {
    let t = monitor.language.text
    let menu = NSMenu()
    let appMenu = NSMenu(title: "Spinora")
    menu.addItem(withTitle: "Spinora", action: nil, keyEquivalent: "").submenu = appMenu
    let languages = NSMenu(title: t("language"))
    menu.addItem(withTitle: t("language"), action: nil, keyEquivalent: "").submenu = languages
    for language in Language.allCases {
      let name = language == .system ? t("system") : language.name
      let option = languages.addItem(
        withTitle: name, action: #selector(selectLanguage(_:)), keyEquivalent: "")
      option.target = self
      option.representedObject = language.rawValue
      option.state = monitor.language == language ? .on : .off
    }
    let themes = NSMenu(title: t("theme"))
    menu.addItem(withTitle: t("theme"), action: nil, keyEquivalent: "").submenu = themes
    let summer = themes.addItem(
      withTitle: "Summer 2000", action: #selector(selectSummer), keyEquivalent: "")
    summer.target = self
    summer.state = monitor.theme.config.name == "Summer 2000" ? .on : .off
    if summer.state == .off {
      themes.addItem(withTitle: monitor.theme.config.name, action: nil, keyEquivalent: "").state =
        .on
    }
    themes.addItem(.separator())
    func command(_ parent: NSMenu, _ key: String, _ action: Selector) {
      parent.addItem(withTitle: t(key), action: action, keyEquivalent: "").target = self
    }
    command(themes, "loadTheme", #selector(chooseTheme))
    command(themes, "classic", #selector(restoreTheme))
    command(themes, "exportTheme", #selector(exportTheme))
    if monitor.canSimulate {
      let simulation = NSMenu(title: t("simulation"))
      menu.addItem(withTitle: t("simulation"), action: nil, keyEquivalent: "").submenu = simulation
      command(simulation, monitor.simulating ? "stopSim" : "startSim", #selector(toggleSimulation))
      if monitor.simulating {
        simulation.addItem(.separator())
        let sliders = NSMenuItem()
        let host = NSHostingView(rootView: SimulationControls(model: monitor))
        host.setFrameSize(host.fittingSize)
        sliders.view = host
        simulation.addItem(sliders)
      }
    }
    let reset = NSMenu(title: t("reset"))
    menu.addItem(withTitle: t("reset"), action: nil, keyEquivalent: "").submenu = reset
    for scope in ResetScope.allCases {
      let option = reset.addItem(
        withTitle: t(scope.rawValue) + "…", action: #selector(confirmReset(_:)), keyEquivalent: "")
      option.target = self
      option.representedObject = scope.rawValue
    }
    appMenu.addItem(
      withTitle: t("hide"), action: #selector(NSApplication.hide(_:)), keyEquivalent: "h")
    appMenu.addItem(
      withTitle: t("quit"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
    let windowMenu = NSMenu(title: t("window"))
    menu.addItem(withTitle: t("window"), action: nil, keyEquivalent: "").submenu = windowMenu
    windowMenu.addItem(
      withTitle: t("close"), action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
    windowMenu.addItem(
      withTitle: t("minimize"), action: #selector(NSWindow.performMiniaturize(_:)),
      keyEquivalent: "m")
    NSApp.mainMenu = menu
  }

  @objc private func confirmReset(_ sender: NSMenuItem) {
    guard let key = sender.representedObject as? String, let scope = ResetScope(rawValue: key)
    else { return }
    let t = monitor.language.text
    let simulated = monitor.simulating
    let alert = NSAlert()
    alert.messageText = t(key)
    alert.informativeText = t(simulated ? "resetSim" : "resetWarning")
    alert.addButton(withTitle: t("cancel")).keyEquivalent = "\r"
    alert.addButton(withTitle: t("reset")).hasDestructiveAction = true
    guard alert.runModal() == .alertSecondButtonReturn, simulated == monitor.simulating else {
      return
    }
    monitor.reset(scope)
  }

  @objc private func toggleSimulation() {
    monitor.setSimulation(!monitor.simulating)
    show()
  }

  private func directory(_ title: String) -> URL? {
    let picker = NSOpenPanel()
    picker.canChooseDirectories = true
    picker.canChooseFiles = false
    picker.canCreateDirectories = true
    picker.title = monitor.language.text(title)
    return picker.runModal() == .OK ? picker.url : nil
  }
  @objc private func chooseTheme() {
    guard let url = directory("loadTheme") else { return }
    do { try monitor.loadTheme(url) } catch {
      let alert = NSAlert()
      alert.messageText = monitor.language.text("badTheme")
      alert.informativeText = error.localizedDescription
      alert.runModal()
    }
  }
  @objc private func selectSummer() { try? monitor.loadTheme(Theme.summerURL) }
  @objc private func restoreTheme() { try? monitor.loadTheme(nil) }
  @objc private func exportTheme() {
    guard let folder = directory("exportTheme") else { return }
    let target = folder.appendingPathComponent("Spinora-Classic")
    do {
      try FileManager.default.copyItem(at: Theme.classicURL, to: target)
      NSWorkspace.shared.activateFileViewerSelecting([target])
    } catch { NSAlert(error: error).runModal() }
  }

  @objc private func selectLanguage(_ sender: NSMenuItem) {
    guard let code = sender.representedObject as? String, let language = Language(rawValue: code)
    else { return }
    monitor.language = language
    configureMenu()
    item.button?.toolTip = "Spinora · " + language.text("tooltip")
  }

  private func configureWindow() {
    let host = NSHostingController(rootView: Panel(model: monitor))
    host.sizingOptions = []
    window = NSWindow(contentViewController: host)
    window.styleMask = [.titled, .closable, .miniaturizable, .fullSizeContentView]
    window.titleVisibility = .hidden
    window.titlebarAppearsTransparent = true
    window.isMovableByWindowBackground = true
    let size = NSSize(width: 800, height: 450)
    window.setFrame(NSRect(origin: .zero, size: size), display: false)
    window.minSize = size
    window.maxSize = size
    window.title = "Spinora"
    window.appearance = NSAppearance(named: .darkAqua)
    window.isReleasedWhenClosed = false
    window.delegate = self
    window.center()
  }

  private func configureStatusItem() {
    item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    item.button?.image = NSImage(
      systemSymbolName: "fanblades.fill", accessibilityDescription: "Spinora")
    item.button?.toolTip = "Spinora · " + monitor.language.text("tooltip")
    item.button?.target = self
    item.button?.action = #selector(show)
  }

  @objc func show() {
    monitor.visible = true
    window.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
  }
  func applicationDidBecomeActive(_ notification: Notification) {
    if let window, !window.isVisible || window.isMiniaturized {
      show()
    }
  }
  func windowDidChangeOcclusionState(_ notification: Notification) {
    monitor.visible = window.occlusionState.contains(.visible)
  }
  func windowWillClose(_ notification: Notification) {
    monitor.visible = false
    monitor.save()
  }
  func windowDidMiniaturize(_ notification: Notification) { monitor.visible = false }
  func windowDidDeminiaturize(_ notification: Notification) { monitor.visible = true }
  func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool
  {
    show()
    return true
  }
  func applicationWillTerminate(_ notification: Notification) { monitor.save() }
}

private struct SimulationControls: View {
  @ObservedObject var model: Monitor
  var body: some View {
    VStack(spacing: 12) {
      ForEach(0..<2) { side in
        let rpm = model.fans[Monitor.displayOrder[side]].rpm ?? 0
        VStack(spacing: 3) {
          HStack {
            Text(model.language.text(side == 0 ? "left" : "right"))
            Spacer()
            Text("\(Int(rpm)) RPM").monospacedDigit()
          }
          Slider(
            value: Binding(get: { rpm }, set: { model.adjust(side: side, rpm: $0) }), in: 0...8000,
            step: 100)
        }
      }
    }.frame(width: 230).padding(14)
  }
}
