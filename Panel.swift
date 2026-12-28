import SwiftUI

private let ice = Color(red: 0.31, green: 0.92, blue: 1)
private let amber = Color(red: 1, green: 0.61, blue: 0.25)
private let night = Color(red: 0.045, green: 0.075, blue: 0.125)
private let bay = NSImage(contentsOf: Bundle.main.url(forResource: "Bay", withExtension: "png")!)!

struct Rotor: View {
  let fan: Fan
  let tint: Color
  let visible: Bool
  @Environment(\.accessibilityReduceMotion) var reduce
  var body: some View {
    let active = fan.speed > 0
    let highlight = active ? tint : Color.gray
    TimelineView(.animation(minimumInterval: 1 / 30, paused: !active || !visible || reduce)) { _ in
      Canvas { c, size in
        c.translateBy(x: 72, y: 72)
        func disc(_ r: CGFloat) -> Path {
          Path(ellipseIn: CGRect(x: -r, y: -r, width: r * 2, height: r * 2))
        }
        c.fill(
          disc(72),
          with: .radialGradient(
            Gradient(colors: [highlight.opacity(0.65), night, .black]), center: .zero,
            startRadius: 12, endRadius: 72))
        c.stroke(disc(69), with: .color(highlight.opacity(0.65)), lineWidth: 1.5)
        c.rotate(by: .degrees(fan.angle(ProcessInfo.processInfo.systemUptime)))
        var blade = Path()
        blade.move(to: CGPoint(x: -4, y: -14))
        blade.addQuadCurve(to: CGPoint(x: 0, y: -66), control: CGPoint(x: -14, y: -42))
        blade.addQuadCurve(to: CGPoint(x: 24, y: -61), control: CGPoint(x: 14, y: -66))
        blade.addQuadCurve(to: CGPoint(x: 4, y: -14), control: CGPoint(x: 1, y: -45))
        blade.closeSubpath()
        for i in 0..<13 {
          let edge = i == 0 ? highlight : Color(red: 0.75, green: 0.81, blue: 0.89)
          c.fill(
            blade,
            with: .linearGradient(
              Gradient(colors: [edge, Color(white: 0.38), night, highlight.opacity(0.45)]),
              startPoint: CGPoint(x: -7, y: -50), endPoint: CGPoint(x: 14, y: -42)))
          c.stroke(blade, with: .color(edge.opacity(0.55)), lineWidth: 0.65)
          c.rotate(by: .degrees(360 / 13.0))
        }
        c.fill(
          disc(21),
          with: .linearGradient(
            Gradient(colors: [.white, .gray, night]), startPoint: CGPoint(x: 0, y: -20),
            endPoint: CGPoint(x: 0, y: 18)))
        c.fill(disc(18), with: .color(night))
        var arc = Path()
        arc.addArc(
          center: .zero, radius: 14, startAngle: .degrees(0), endAngle: .degrees(235),
          clockwise: false)
        c.stroke(arc, with: .color(highlight), lineWidth: 2)
        c.fill(disc(6), with: .color(highlight))
      }
    }.frame(width: 144, height: 144).accessibilityHidden(true)
  }
}

struct Panel: View {
  @ObservedObject var model: Monitor
  func index(_ side: Int) -> Int { model.flipped ? 1 - side : side }
  func stats(_ side: Int) -> some View {
    let id = index(side)
    let fan = model.fans[id]
    let active = fan.speed > 0
    let tint = side == 0 ? ice : amber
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
          Rotor(fan: model.fans[index(i)], tint: i == 0 ? ice : amber, visible: model.visible)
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
