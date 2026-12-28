import SwiftUI

struct Rotor: NSViewRepresentable {
  let fan: Fan
  let visible: Bool
  let artwork: Theme.Wheel
  let speedScale: Double
  @Environment(\.accessibilityReduceMotion) var reduce

  final class Wheel: NSView {
    let wake = CALayer()
    let disc = CALayer()
    init(artwork: Theme.Wheel) {
      let frame = NSRect(
        x: 0, y: 0, width: artwork.position.diameter, height: artwork.position.diameter)
      super.init(frame: frame)
      wantsLayer = true
      wake.frame = bounds
      wake.contents = artwork.wake
      wake.minificationFilter = .trilinear
      wake.speed = 0
      layer!.addSublayer(wake)
      disc.frame = bounds
      disc.contents = artwork.image
      disc.minificationFilter = .trilinear
      layer!.addSublayer(disc)
      let spin = CABasicAnimation(keyPath: "transform.rotation.z")
      spin.fromValue = 0.0
      spin.toValue = -2 * Double.pi
      spin.duration = 1
      spin.repeatCount = .infinity
      spin.timingFunction = CAMediaTimingFunction(name: .linear)
      spin.preferredFrameRateRange = CAFrameRateRange(minimum: 60, maximum: 120, preferred: 120)
      disc.speed = 0
      wake.add(spin, forKey: "reflection")
      disc.add(spin, forKey: "spin")
    }
    override func layout() {
      super.layout()
      CATransaction.begin()
      CATransaction.setDisableActions(true)
      for layer in [disc, wake] {
        layer.bounds = bounds
        layer.position = CGPoint(x: bounds.midX, y: bounds.midY)
      }
      CATransaction.commit()
    }
    required init?(coder: NSCoder) { nil }
    func setSpeed(_ rate: Float) {
      guard rate != disc.speed else { return }
      // Rebase local time so every RPM change preserves the displayed angle.
      let now = CACurrentMediaTime()
      let local = disc.convertTime(now, from: nil)
      CATransaction.begin()
      CATransaction.setDisableActions(true)
      // The slower light streaks keep motion legible above the display sampling rate.
      wake.timeOffset = wake.convertTime(now, from: nil)
      wake.beginTime = now
      wake.speed = min(rate, 4.5 * rate / (rate + 26))
      disc.opacity = wake.contents == nil ? 1 : max(0.12, 1 / (1 + rate * rate / 260))
      disc.beginTime = now
      disc.timeOffset = local
      disc.speed = rate
      CATransaction.commit()
    }
  }
  func makeNSView(context: Context) -> Wheel {
    Wheel(artwork: artwork)
  }
  func updateNSView(_ view: Wheel, context: Context) {
    view.setSpeed(
      visible && !reduce
        ? Float(artwork.position.visualRPM(fan.rpm, defaultScale: speedScale) / 60) : 0)
  }
}
