import SwiftUI

struct Fan {
  var counter: Counter
  var rpm: Double?
  var speed: Double { (rpm ?? 0) / 60 }
  mutating func update(_ value: Double?, _ now: Double) {
    rpm = value.flatMap { (0...15000).contains($0) ? $0 : nil }
    counter.sample(rpm, at: now)
  }
}

enum ResetScope: String, CaseIterable {
  case turns = "resetTurns"
  case time = "resetTime"
  case both = "resetBoth"
}

@MainActor
final class Monitor: ObservableObject {
  private var smc = SMC()
  private let prefs: UserDefaults
  @Published private(set) var usage: UsageTime
  @Published var fans: [Fan]
  static let displayOrder = [1, 0]
  @Published var language: Language { didSet { prefs.set(language.rawValue, forKey: "language") } }
  @Published var visible = true
  @Published private(set) var theme = Theme.classic
  @Published private(set) var simulating = false
  private(set) var canSimulate = false
  var menuChanged: (() -> Void)?
  private var missingSamples = 0
  private var simulatedRPM = [2800.0, 2200.0]
  private var activity: NSObjectProtocol?
  private var timer: Timer?
  private var ticks = 0
  init(_ prefs: UserDefaults = .standard) {
    self.prefs = prefs
    language = Language(rawValue: prefs.string(forKey: "language") ?? "") ?? .system
    usage = UsageTime(seconds: prefs.double(forKey: "usageSeconds"))
    fans = (0..<2).map { Fan(counter: Counter(turns: prefs.double(forKey: "turns\($0)"))) }
  }
  func loadTheme(_ folder: URL?) throws {
    theme = try folder.map { try Theme(folder: $0) } ?? Theme.classic
    let summer = folder == Theme.summerURL
    prefs.set(summer, forKey: "summerTheme")
    prefs.set(summer ? nil : folder?.path, forKey: "themePath")
    menuChanged?()
  }

  func reset(_ scope: ResetScope) {
    let now = ProcessInfo.processInfo.systemUptime
    if scope != .time {
      for i in fans.indices {
        let rpm = fans[i].rpm
        fans[i].counter = Counter()
        fans[i].update(rpm, now)
      }
    }
    if scope != .turns {
      usage = UsageTime()
      usage.sample(at: now, valid: fans.contains { $0.rpm != nil })
    }
    save()
  }

  func setSimulation(_ enabled: Bool) {
    guard enabled != simulating, !enabled || canSimulate else { return }
    if enabled { save() }
    simulating = enabled
    fans = (0..<2).map {
      Fan(counter: Counter(turns: enabled ? 0 : prefs.double(forKey: "turns\($0)")))
    }
    usage = UsageTime(seconds: enabled ? 0 : prefs.double(forKey: "usageSeconds"))
    if enabled { sample(simulatedRPM, at: ProcessInfo.processInfo.systemUptime) }
    menuChanged?()
  }

  func adjust(side: Int, rpm: Double) {
    guard simulating, rpm.isFinite else { return }
    simulatedRPM[Self.displayOrder[side]] = min(8000, max(0, rpm))
    sample(simulatedRPM, at: ProcessInfo.processInfo.systemUptime)
  }

  func ingest(_ readings: [Double?], count: Double?, at now: TimeInterval) {
    let detected = readings.contains {
      if let value = $0 { return (0...15000).contains(value) }
      return false
    }
    missingSamples = detected ? 0 : missingSamples + 1
    let available = !detected && (canSimulate || count == 0 || missingSamples >= 3)
    if canSimulate != available {
      canSimulate = available
      if !available && simulating { setSimulation(false) } else { menuChanged?() }
    }
    sample(simulating ? simulatedRPM : readings, at: now)
  }

  private func sample(_ values: [Double?], at now: TimeInterval) {
    for i in fans.indices { fans[i].update(values[i], now) }
    usage.sample(at: now, valid: fans.contains { $0.rpm != nil })
  }

  func poll() {
    if smc == nil { smc = SMC() }
    let now = ProcessInfo.processInfo.systemUptime
    let count = smc?.read("FNum")
    let readings: [Double?] = fans.indices.map { i in
      if let count, Double(i) >= count { return nil }
      return smc?.read("F\(i)Ac")
    }
    ingest(readings, count: count, at: now)
    if count != 0 && readings.allSatisfy({ $0 == nil }) { smc = nil }
    ticks += 1
    if ticks % 10 == 0 { save() }
  }
  func save() {
    guard !simulating else { return }
    prefs.set(usage.seconds, forKey: "usageSeconds")
    for i in fans.indices { prefs.set(fans[i].counter.turns, forKey: "turns\(i)") }
  }
  func start() {
    if prefs.bool(forKey: "summerTheme") {
      try? loadTheme(Theme.summerURL)
    } else if let path = prefs.string(forKey: "themePath") {
      try? loadTheme(URL(fileURLWithPath: path))
    }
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
    usage.sample(at: ProcessInfo.processInfo.systemUptime, valid: false)
    save()
    smc = nil
    for i in fans.indices { fans[i].update(nil, ProcessInfo.processInfo.systemUptime) }
  }
}
