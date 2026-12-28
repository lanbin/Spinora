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
    let menu = NSMenu()
    let appMenu = NSMenu(title: "Spinora")
    menu.addItem(withTitle: "Spinora", action: nil, keyEquivalent: "").submenu = appMenu
    appMenu.addItem(
      withTitle: "隐藏 Spinora", action: #selector(NSApplication.hide(_:)), keyEquivalent: "h")
    appMenu.addItem(
      withTitle: "退出 Spinora", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
    let windowMenu = NSMenu(title: "窗口")
    menu.addItem(withTitle: "窗口", action: nil, keyEquivalent: "").submenu = windowMenu
    windowMenu.addItem(
      withTitle: "关闭窗口", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
    windowMenu.addItem(
      withTitle: "最小化", action: #selector(NSWindow.performMiniaturize(_:)), keyEquivalent: "m")
    NSApp.mainMenu = menu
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
    item.button?.toolTip = "Spinora · 查看风扇转速和累计圈数"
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
