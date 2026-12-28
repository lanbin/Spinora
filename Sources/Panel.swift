import SwiftUI

private let ice = Color(red: 0.31, green: 0.92, blue: 1)
private let night = Color(red: 0.045, green: 0.075, blue: 0.125)
private let bay = NSImage(contentsOf: Bundle.main.url(forResource: "Bay", withExtension: "png")!)!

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
