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
    convenience init(artwork: Theme.Wheel) {
      self.init(
        diameter: artwork.position.diameter, image: artwork.image, blur: artwork.wake, key: "spin")
    }
    init(diameter: CGFloat, image: NSImage, blur: NSImage?, key: String) {
      let frame = NSRect(
        x: 0, y: 0, width: diameter, height: diameter)
      super.init(frame: frame)
      wantsLayer = true
      wake.frame = bounds
      wake.contents = blur
      wake.minificationFilter = .trilinear
      wake.speed = 0
      layer!.addSublayer(wake)
      disc.frame = bounds
      disc.contents = image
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
      if blur != nil { wake.add(spin, forKey: "reflection") }
      disc.add(spin, forKey: key)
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

// Clip two full reels around the same centers as their respective spindles.
// A separate fixed overlay carries the printed scale and glass highlights.
struct TapeWindowView: NSViewRepresentable {
  let artwork: Theme.TapeArtwork
  @ObservedObject var model: Monitor
  @Environment(\.accessibilityReduceMotion) var reduce

  final class WindowView: NSView {
    let reels: [Rotor.Wheel]
    init(_ art: Theme.TapeArtwork, theme: Theme) {
      let f = art.frame
      reels = [f.leftDiameter, f.rightDiameter].map {
        Rotor.Wheel(diameter: $0, image: art.tape, blur: nil, key: "tapeSpin")
      }
      super.init(frame: NSRect(x: 0, y: 0, width: f.width, height: f.height))
      wantsLayer = true
      layer!.backgroundColor = NSColor(srgbRed: 0.10, green: 0.09, blue: 0.095, alpha: 1).cgColor
      layer!.masksToBounds = true
      layer!.cornerRadius = f.radius
      let viewport = bounds
      for (side, reel) in reels.enumerated() {
        let center = theme.wheels[side].position
        reel.setFrameOrigin(
          NSPoint(
            x: viewport.midX + center.x - f.x - reel.bounds.midX,
            y: viewport.midY + f.y - center.y - reel.bounds.midY))
        addSubview(reel)
      }
      let glass = NSView(frame: viewport)
      glass.wantsLayer = true
      glass.layer!.contents = art.glass
      addSubview(glass)
    }
    required init?(coder: NSCoder) { nil }
  }
  func makeNSView(context: Context) -> WindowView { WindowView(artwork, theme: model.theme) }
  func updateNSView(_ view: WindowView, context: Context) {
    for (side, reel) in view.reels.enumerated() {
      let rpm = model.fans[Monitor.displayOrder[side]].rpm
      let visual = model.theme.wheels[side].position.visualRPM(
        rpm, defaultScale: model.theme.config.speedScale ?? 1)
      reel.setSpeed(model.visible && !reduce ? Float(visual / 60) : 0)
    }
  }
}
