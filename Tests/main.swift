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
if m.fans.contains(where: { $0.rpm == nil }) {
  print("Dual-fan hardware unavailable. Using sample RPM for rendering checks.")
  m.ingest([900, 1800], count: 2, at: 1)
  m.ingest([900, 1800], count: 2, at: 2)
}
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
if CommandLine.arguments.contains("--summer") {
  try m.loadTheme(Theme.summerURL)
  precondition(m.theme.colors.total != .white)
  let left = m.theme.config.left
  let right = m.theme.config.right
  precondition(left.visualRPM(4000, defaultScale: 0.008) == 32)
  precondition(right.visualRPM(4000, defaultScale: 0.008) == 38)
  precondition(right.visualRPM(0, defaultScale: 0.008) == 0)
  precondition(right.visualRPM(nil, defaultScale: 0.008) == 0)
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
func rotors(_ layer: CALayer, key: String = "spin") -> [CALayer] {
  if layer.animation(forKey: key) != nil { return [layer] }
  return (layer.sublayers ?? []).flatMap { rotors($0, key: key) }
}
RunLoop.main.run(until: Date().addingTimeInterval(0.25))
let wheels = rotors(view.layer!)
precondition(wheels.count == 2)
let tapeLayers = rotors(view.layer!, key: "tapeSpin")
precondition(tapeLayers.count == (m.theme.tapeArtwork == nil ? 0 : 2))
for (i, layer) in tapeLayers.enumerated() { precondition(layer.speed == wheels[i].speed) }
let first = wheels.map { $0.presentation()?.transform.m11 }
RunLoop.main.run(until: Date().addingTimeInterval(0.3))
for (i, wheel) in wheels.enumerated() {
  let second = wheel.presentation()?.transform.m11
  print("rotation", i, first[i] as Any, second as Any)
  precondition(
    abs(
      Double(wheel.speed) - m.theme.wheels[i].position.visualRPM(
        m.fans[Monitor.displayOrder[i]].rpm, defaultScale: m.theme.config.speedScale ?? 1) / 60)
      < 0.001
      || NSWorkspace.shared.accessibilityDisplayShouldReduceMotion)
}

if !tapeLayers.isEmpty && !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
  m.ingest([3000, 0], count: 2, at: ProcessInfo.processInfo.systemUptime)
  RunLoop.main.run(until: Date().addingTimeInterval(0.2))
  precondition(tapeLayers[0].speed == 0 && wheels[0].speed == 0)
  precondition(tapeLayers[1].speed == 0.5 && wheels[1].speed == 0.5)
  m.visible = false
  RunLoop.main.run(until: Date().addingTimeInterval(0.2))
  precondition(tapeLayers.allSatisfy { $0.speed == 0 })
  print("Tape and spindles: independent stop, 30 RPM and pause passed")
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

// Exercise reset and simulation against an isolated preferences domain.
let sandbox = Monitor(prefs)
sandbox.ingest([600, 1200], count: 2, at: 1)
sandbox.ingest([600, 1200], count: 2, at: 2)
let savedTime = sandbox.usage.seconds
sandbox.reset(.turns)
precondition(
  sandbox.fans.allSatisfy { $0.counter.turns == 0 } && sandbox.usage.seconds == savedTime)
let start = ProcessInfo.processInfo.systemUptime
sandbox.ingest([600, 1200], count: 2, at: start + 1)
let totals = sandbox.fans.map { $0.counter.turns }
sandbox.reset(.time)
precondition(
  totals[0] > 0 && sandbox.usage.seconds == 0 && sandbox.fans.map { $0.counter.turns } == totals)
sandbox.ingest([0, nil], count: 1, at: start + 2)
sandbox.setSimulation(true)
precondition(!sandbox.canSimulate && !sandbox.simulating)
for offset in 3...5 { sandbox.ingest([nil, nil], count: nil, at: start + Double(offset)) }
precondition(sandbox.canSimulate)
let realTurns = sandbox.fans.map { $0.counter.turns }
let realTime = sandbox.usage.seconds
sandbox.setSimulation(true)
sandbox.adjust(side: 0, rpm: 0)
sandbox.adjust(side: 1, rpm: 4500)
sandbox.reset(.both)
sandbox.ingest([nil, nil], count: 0, at: ProcessInfo.processInfo.systemUptime + 1)
precondition(sandbox.fans[1].counter.turns == 0 && sandbox.fans[0].counter.turns >= 74)
sandbox.save()
sandbox.ingest([0, 0], count: 2, at: start + 9)
precondition(
  !sandbox.simulating && sandbox.fans.map { $0.counter.turns } == realTurns
    && sandbox.usage.seconds == realTime)
sandbox.reset(.both)
let check = Monitor(prefs)
precondition(check.fans.allSatisfy { $0.counter.turns == 0 } && check.usage.seconds == 0)
sandbox.ingest([nil, nil], count: 0, at: start + 10)
precondition(sandbox.canSimulate)
print("Reset, simulation, zero RPM and recovery passed")

let custom = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
try FileManager.default.copyItem(at: Theme.classicURL, to: custom)
defer { try? FileManager.default.removeItem(at: custom) }
let file = custom.appendingPathComponent("theme.json")
let json = try String(contentsOf: file, encoding: .utf8)
try json.replacingOccurrences(of: "136", with: "157").write(
  to: file, atomically: true, encoding: .utf8)
try sandbox.loadTheme(custom)
precondition(sandbox.theme.wheels[0].position.x == 157)
try json.replacingOccurrences(of: "Bay.png", with: "../Bay.png").write(
  to: file, atomically: true, encoding: .utf8)
do {
  try sandbox.loadTheme(custom)
  fatalError("Accepted an invalid theme")
} catch {}
precondition(sandbox.theme.wheels[0].position.x == 157)
try sandbox.loadTheme(nil)
precondition(sandbox.theme === Theme.classic)
print("Theme import, validation and restoration passed")
