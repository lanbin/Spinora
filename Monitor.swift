import SwiftUI

struct Fan {
  var counter: Counter
  var rpm: Double?
  var phase = 0.0
  var stamp = ProcessInfo.processInfo.systemUptime
  var speed: Double { (rpm ?? 0) / 7500 }
  func angle(_ now: Double) -> Double { phase + max(0, now - stamp) * speed * 360 }
  mutating func update(_ value: Double?, _ now: Double) {
    phase = angle(now).truncatingRemainder(dividingBy: 360)
    stamp = now
    rpm = value.flatMap { (0...15000).contains($0) ? $0 : nil }
    counter.sample(rpm, at: now)
  }
}

@MainActor
final class Monitor: ObservableObject {
  private var smc = SMC()
  private let prefs: UserDefaults
  @Published var fans: [Fan]
  @Published var flipped: Bool { didSet { prefs.set(flipped, forKey: "flip") } }
  @Published var visible = true
  private var activity: NSObjectProtocol?
  private var timer: Timer?
  private var ticks = 0
  init(_ prefs: UserDefaults = .standard) {
    self.prefs = prefs
    flipped = prefs.bool(forKey: "flip")
    fans = (0..<2).map { Fan(counter: Counter(turns: prefs.double(forKey: "turns\($0)"))) }
  }
  func poll() {
    if smc == nil { smc = SMC() }
    let now = ProcessInfo.processInfo.systemUptime
    for i in fans.indices { fans[i].update(smc?.read("F\(i)Ac"), now) }
    if fans.contains(where: { $0.rpm == nil }) { smc = nil }
    ticks += 1
    if ticks % 10 == 0 { save() }
  }
  func save() {
    for i in fans.indices { prefs.set(fans[i].counter.turns, forKey: "turns\(i)") }
  }
  func start() {
    activity = ProcessInfo.processInfo.beginActivity(
      options: .userInitiatedAllowingIdleSystemSleep, reason: "Sample fan RPM in the menu bar")
    poll()
    let t = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
      MainActor.assumeIsolated { self?.poll() }
    }
    t.tolerance = 0.08
    RunLoop.main.add(t, forMode: .common)
    timer = t
    NSWorkspace.shared.notificationCenter.addObserver(
      self, selector: #selector(sleeping), name: NSWorkspace.willSleepNotification, object: nil)
  }
  @objc func sleeping() {
    save()
    smc = nil
    for i in fans.indices { fans[i].update(nil, ProcessInfo.processInfo.systemUptime) }
  }
}
