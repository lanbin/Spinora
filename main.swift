import SwiftUI

@MainActor
final class Delegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
  let monitor = Monitor()
  var window: NSWindow!
  var item: NSStatusItem!
  func applicationDidFinishLaunching(_ notification: Notification) {
    monitor.start()
    let host = NSHostingController(rootView: Panel(model: monitor))
    window = NSWindow(contentViewController: host)
    window.styleMask = [.titled, .closable, .miniaturizable]
    window.title = "风轮 · Fan Log"
    window.appearance = NSAppearance(named: .darkAqua)
    window.isReleasedWhenClosed = false
    window.delegate = self
    window.center()
    item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    item.button?.image = NSImage(systemSymbolName: "fanblades.fill", accessibilityDescription: "风轮")
    item.button?.toolTip = "风轮 · 查看风扇转速和累计圈数"
    item.button?.target = self
    item.button?.action = #selector(show)
    show()
  }
  @objc func show() {
    monitor.visible = true
    window.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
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
let app = NSApplication.shared
#if FANLOG_TEST
  let suite = "FanTest-" + UUID().uuidString
  let prefs = UserDefaults(suiteName: suite)!
  defer { prefs.removePersistentDomain(forName: suite) }
  let m = Monitor(prefs)
  m.poll()
  Thread.sleep(forTimeInterval: 1)
  m.poll()
  m.save()
  let restored = Monitor(prefs)
  for i in 0..<2 {
    print(i, m.fans[i].rpm as Any, m.fans[i].counter.turns, restored.fans[i].counter.turns)
    precondition(m.fans[i].rpm != nil && m.fans[i].counter.turns == restored.fans[i].counter.turns)
  }
  var c = Counter()
  c.sample(1200, at: 0)
  c.sample(2400, at: 1)
  c.sample(0, at: 2)
  c.sample(nil, at: 3)
  c.sample(3600, at: 4)
  c.sample(6000, at: 14)
  precondition(c.turns == 50)
  let view = NSHostingView(rootView: Panel(model: m))
  view.setFrameSize(view.fittingSize)
  let window = NSWindow(
    contentRect: view.bounds, styleMask: [.borderless], backing: .buffered, defer: false)
  window.contentView = view
  view.layoutSubtreeIfNeeded()
  let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds)!
  view.cacheDisplay(in: view.bounds, to: rep)
  try! rep.representation(using: .png, properties: [:])!.write(
    to: URL(fileURLWithPath: "preview.png"))
  window.center()
  window.orderFrontRegardless()
  func rotors(_ layer: CALayer) -> [CALayer] {
    if layer.animation(forKey: "spin") != nil { return [layer] }
    return (layer.sublayers ?? []).flatMap(rotors)
  }
  RunLoop.main.run(until: Date().addingTimeInterval(0.25))
  let wheels = rotors(view.layer!)
  precondition(wheels.count == 2)
  let first = wheels.map { $0.presentation()?.transform.m11 }
  RunLoop.main.run(until: Date().addingTimeInterval(0.3))
  for (i, wheel) in wheels.enumerated() {
    let second = wheel.presentation()?.transform.m11
    print("rotation", i, first[i] as Any, second as Any)
    precondition(
      abs(Double(wheel.speed) - (m.fans[i].rpm ?? 0) / 60) < 0.001
        || NSWorkspace.shared.accessibilityDisplayShouldReduceMotion)
  }
#else
  let delegate = Delegate()
  app.delegate = delegate
  app.run()
#endif
