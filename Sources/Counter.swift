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
