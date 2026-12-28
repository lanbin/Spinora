import SwiftUI

private let ice = Color(red: 0.31, green: 0.92, blue: 1)
private let night = Color(red: 0.045, green: 0.075, blue: 0.125)
private let bay = NSImage(contentsOf: Bundle.main.url(forResource: "Bay", withExtension: "png")!)!

private struct Rotor: NSViewRepresentable {
  let fan: Fan
  let visible: Bool
  @Environment(\.accessibilityReduceMotion) var reduce

  final class Wheel: NSView {
    static let image = NSImage(
      contentsOf: Bundle.main.url(forResource: "Rotor", withExtension: "png")!)!
    static let wakeImage = NSImage(
      contentsOf: Bundle.main.url(forResource: "Wake", withExtension: "png")!)!
    let wake = CALayer()
    let disc = CALayer()
    override init(frame: NSRect) {
      super.init(frame: frame)
      wantsLayer = true
      wake.frame = bounds
      wake.contents = Self.wakeImage
      wake.minificationFilter = .trilinear
      wake.speed = 0
      layer!.addSublayer(wake)
      disc.frame = bounds
      disc.contents = Self.image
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
      disc.opacity = max(0.12, 1 / (1 + rate * rate / 260))
      disc.beginTime = now
      disc.timeOffset = local
      disc.speed = rate
      CATransaction.commit()
    }
  }
  func makeNSView(context: Context) -> Wheel {
    Wheel(frame: NSRect(x: 0, y: 0, width: 144, height: 144))
  }
  func updateNSView(_ view: Wheel, context: Context) {
    view.setSpeed(visible && !reduce ? Float(fan.speed) : 0)
  }
}

struct Panel: View {
  @ObservedObject var model: Monitor
  func index(_ side: Int) -> Int { model.flipped ? 1 - side : side }
  func stats(_ side: Int) -> some View {
    let id = index(side)
    let fan = model.fans[id]
    let active = fan.speed > 0
    let tint = ice
    return VStack(alignment: .leading, spacing: 7) {
      HStack {
        Text(side == 0 ? "左风扇" : "右风扇").bold()
        Text("F\(id)").font(.system(size: 11, design: .monospaced)).opacity(0.6)
        Spacer()
        Circle().fill(active ? tint : .gray).frame(width: 6, height: 6)
        Text(fan.rpm == nil ? "未读取" : active ? "运转中" : "已停转").font(.caption).foregroundStyle(
          active ? tint : .gray)
      }
      HStack(alignment: .firstTextBaseline, spacing: 5) {
        Text(fan.rpm.map { String(Int($0.rounded())) } ?? "—").font(
          .system(size: 32, weight: .bold, design: .rounded)
        ).monospacedDigit()
        Text("RPM").font(.caption.bold()).foregroundStyle(tint)
      }
      HStack(spacing: 5) {
        Text("累计约").opacity(0.72)
        Text(Int(fan.counter.turns).formatted()).font(
          .system(size: 17, weight: .semibold, design: .rounded)
        ).monospacedDigit()
        Text("圈").opacity(0.72)
      }.lineLimit(1).minimumScaleFactor(0.7)
    }.padding(.horizontal, 22).padding(.vertical, 16).frame(maxWidth: .infinity)
  }
  var body: some View {
    VStack(spacing: 0) {
      ZStack(alignment: .topLeading) {
        Image(nsImage: bay).resizable().frame(width: 540, height: 360)
        ForEach(0..<2) { i in
          Rotor(fan: model.fans[index(i)], visible: model.visible)
            .frame(width: 144, height: 144).saturation(model.fans[index(i)].speed > 0 ? 1 : 0)
            .accessibilityHidden(true)
            .position(x: i == 0 ? 92 : 448, y: 175)
        }
      }.frame(width: 540, height: 360)
      HStack(spacing: 0) {
        stats(0)
        Rectangle().fill(.white.opacity(0.17)).frame(width: 1, height: 84)
        stats(1)
      }
      Divider()
      HStack(spacing: 14) {
        Label("每秒采样 · 关闭窗口后继续记录", systemImage: "waveform.path.ecg").opacity(0.7)
        Spacer()
        Button {
          model.flipped.toggle()
        } label: {
          Label("左右互换", systemImage: "arrow.left.arrow.right")
        }
        .help("仅交换显示位置，历史圈数跟随风扇编号")
        Button("退出") { NSApp.terminate(nil) }
      }.buttonStyle(.plain).font(.system(size: 12)).padding(.horizontal, 22).padding(.vertical, 13)
    }.frame(width: 540).background(night).foregroundStyle(.white).environment(\.colorScheme, .dark)
  }
}
