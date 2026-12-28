import SwiftUI

private let ice = Color(red: 0.31, green: 0.92, blue: 1)
private let night = Color(red: 0.045, green: 0.075, blue: 0.125)
private let bay = NSImage(contentsOf: Bundle.main.url(forResource: "Bay", withExtension: "png")!)!

struct Panel: View {
  @ObservedObject var model: Monitor
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  private func stats(_ side: Int) -> some View {
    let id = Monitor.displayOrder[side]
    let fan = model.fans[id]
    let active = fan.speed > 0
    let turns = Int(fan.counter.turns)
    return VStack(spacing: 9) {
      HStack(spacing: 8) {
        Text(side == 0 ? "左风扇" : "右风扇").font(.system(size: 14, weight: .medium))
        Text("F\(id)").font(.system(size: 12, design: .monospaced)).opacity(0.6)
        Spacer()
        Circle().fill(active ? ice : .gray).frame(width: 6, height: 6)
        Text(fan.rpm == nil ? "未读取" : active ? "运转中" : "已停转")
          .font(.system(size: 12)).foregroundStyle(active ? ice : .gray)
      }
      HStack(alignment: .firstTextBaseline, spacing: 6) {
        Text(fan.rpm.map { String(Int($0.rounded())) } ?? "—")
          .font(.system(size: 34, weight: .light)).monospacedDigit()
        Text("RPM").font(.system(size: 12)).foregroundStyle(ice)
        Spacer(minLength: 10)
        Text("累计约").opacity(0.7)
        Text(turns.formatted())
          .font(.system(size: 24, weight: .regular)).monospacedDigit()
          .contentTransition(.numericText(countsDown: false))
          .animation(reduceMotion || !model.visible ? nil : .easeOut(duration: 0.55), value: turns)
        Text("圈").opacity(0.7)
      }.lineLimit(1).minimumScaleFactor(0.65)
    }.padding(.horizontal, 26).frame(maxWidth: .infinity)
  }

  var body: some View {
    VStack(spacing: 0) {
      ZStack {
        Image(nsImage: bay).resizable().scaledToFill().frame(width: 800, height: 344).offset(y: 6)
        ForEach(0..<2) { side in
          let fan = model.fans[Monitor.displayOrder[side]]
          Rotor(fan: fan, visible: model.visible)
            .frame(width: 212, height: 212).saturation(fan.speed > 0 ? 1 : 0)
            .accessibilityHidden(true)
            .position(x: side == 0 ? 136 : 664, y: 170)
        }
      }.frame(width: 800, height: 344).clipped()
      HStack(spacing: 0) {
        stats(0)
        Rectangle().fill(.white.opacity(0.17)).frame(width: 1, height: 64)
        stats(1)
      }.frame(height: 106)
    }.frame(width: 800, height: 450).background(night).foregroundStyle(.white)
      .environment(\.colorScheme, .dark).ignoresSafeArea()
  }
}
