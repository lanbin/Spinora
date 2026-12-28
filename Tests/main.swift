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
precondition(NSFont(name: Numerals.name, size: 14) != nil)
let m = Monitor(prefs)
if let code = ProcessInfo.processInfo.environment["SPINORA_TEST_LANG"],
  let lang = Language(rawValue: code)
{
  m.language = lang
}
print("Display:", m.language.text("left"), m.language.text("time"), Numerals.name)
m.poll()
Thread.sleep(forTimeInterval: 1)
m.poll()
m.save()
let restored = Monitor(prefs)
precondition(m.language == restored.language)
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
window.center()
window.orderFrontRegardless()
RunLoop.main.run(until: Date().addingTimeInterval(0.3))
view.layoutSubtreeIfNeeded()
let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds)!
view.cacheDisplay(in: view.bounds, to: rep)
try! rep.representation(using: .png, properties: [:])!.write(
  to: URL(fileURLWithPath: "preview.png"))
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

let counterView = RollingTotal.Display(frame: NSRect(x: 0, y: 0, width: 144, height: 18))
counterView.update(123456, animated: false)
counterView.update(123457, animated: true)
let columns = counterView.layer!.sublayers!
precondition(columns[0].animation(forKey: "count") != nil)
precondition(columns.dropFirst().allSatisfy { $0.animation(forKey: "count") == nil })
counterView.update(123500, animated: true)
precondition(columns.prefix(3).allSatisfy { $0.animation(forKey: "count") != nil })
precondition(columns.dropFirst(3).allSatisfy { $0.animation(forKey: "count") == nil })

counterView.update(123550, animated: true)
let units = columns[0].animation(forKey: "count") as! CAKeyframeAnimation
precondition(units.values?.count == 51 && units.keyTimes?.count == 51)
precondition(columns[2].animation(forKey: "count") == nil)
counterView.update(123550, animated: false)
precondition(columns.allSatisfy { $0.animation(forKey: "count") == nil })

let live = RollingTotal.Display(frame: NSRect(x: 0, y: 0, width: 144, height: 18))
window.contentView = live
live.update(1000, animated: false)
RunLoop.main.run(until: Date().addingTimeInterval(0.1))
live.update(1050, animated: true)
let loop = live.layer!.sublayers![0]
var observed = Set<CGFloat>()
for _ in 0..<16 {
  RunLoop.main.run(until: Date().addingTimeInterval(0.035))
  if let x = loop.presentation()?.contentsRect.origin.x { observed.insert(x) }
}
print("Distinct unit digits during half a second:", observed.count)
precondition(observed.count > 2)
