import Foundation

struct Counter {
  private(set) var turns: Double = 0
  private var last: (time: Double, rpm: Double)?
  init(turns: Double = 0) { self.turns = turns }
  mutating func sample(_ rpm: Double?, at time: Double) {
    guard let rpm, rpm.isFinite, rpm >= 0 else {
      last = nil
      return
    }
    if let last {
      let dt = time - last.time
      if dt > 0 && dt <= 3 { turns += (rpm + last.rpm) * dt / 120 }
    }
    last = (time, rpm)
  }
}

struct UsageTime {
  private(set) var seconds: TimeInterval
  private var previous: TimeInterval?
  init(seconds: TimeInterval = 0) { self.seconds = seconds }

  mutating func sample(at now: TimeInterval, valid: Bool) {
    defer { previous = valid ? now : nil }
    guard valid, let previous else { return }
    let interval = now - previous
    if interval > 0 && interval <= 3 { seconds += interval }
  }

  var display: String {
    let total = Int(seconds)
    return String(format: "%02d:%02d:%02d", total / 3600, total / 60 % 60, total % 60)
  }
}
