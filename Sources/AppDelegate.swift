import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
  let monitor = Monitor()
  var window: NSWindow!
  var item: NSStatusItem!
  func applicationDidFinishLaunching(_ notification: Notification) {
    configureMenu()
    monitor.start()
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
    appMenu.addItem(withTitle: t("language"), action: nil, keyEquivalent: "").submenu = languages
    for language in Language.allCases {
      let name = language == .system ? t("system") : language.name
      let option = languages.addItem(
        withTitle: name, action: #selector(selectLanguage(_:)), keyEquivalent: "")
      option.target = self
      option.representedObject = language.rawValue
      option.state = monitor.language == language ? .on : .off
    }
    appMenu.addItem(.separator())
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
