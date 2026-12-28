import SwiftUI

let app = NSApplication.shared

precondition(app.activationPolicy() == .regular)
let suite = "SpinoraTest-" + UUID().uuidString
let prefs = UserDefaults(suiteName: suite)!
defer { prefs.removePersistentDomain(forName: suite) }
var usage = UsageTime(seconds: 359999)
usage.sample(at: 1, valid: true)
usage.sample(at: 2, valid: true)
usage.sample(at: 3, valid: false)
usage.sample(at: 4, valid: true)
usage.sample(at: 20, valid: true)
precondition(usage.display == "100:00:00")
let m = Monitor(prefs)
m.poll()
Thread.sleep(forTimeInterval: 1)
m.poll()
m.save()
let restored = Monitor(prefs)
precondition(m.usage.seconds > 0 && m.usage.seconds == restored.usage.seconds)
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
if CommandLine.arguments.contains("--long-count") {
  m.fans[0].counter = Counter(turns: 999_999_999_999)
  m.fans[1].counter = Counter(turns: 12_345_678_901_234)
}
let view = NSHostingView(rootView: Panel(model: m))
view.setFrameSize(view.fittingSize)
precondition(view.bounds.size == NSSize(width: 800, height: 450))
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
    abs(Double(wheel.speed) - (m.fans[Monitor.displayOrder[i]].rpm ?? 0) / 60) < 0.001
      || NSWorkspace.shared.accessibilityDisplayShouldReduceMotion)
}
