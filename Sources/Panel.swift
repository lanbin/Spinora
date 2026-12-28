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
    return VStack(spacing: 8) {
      HStack(spacing: 7) {
        Text(side == 0 ? "左风扇" : "右风扇").font(.system(size: 13, weight: .medium))
        Text("F\(id)").foregroundStyle(.secondary)
        Circle().fill(active ? ice : .gray).frame(width: 5, height: 5)
        Text(fan.rpm == nil ? "未读取" : active ? "运转中" : "已停转")
          .foregroundStyle(.secondary)
        Spacer()
        Text("累计圈数").foregroundStyle(.secondary)
      }.font(.system(size: 12))
      HStack(alignment: .firstTextBaseline, spacing: 5) {
        Text(fan.rpm.map { String(Int($0.rounded())) } ?? "—")
          .font(.system(size: 29)).monospacedDigit()
        Text("RPM").font(.system(size: 12)).foregroundStyle(.secondary)
        Spacer(minLength: 12)
        Text(turns.formatted())
          .font(.system(size: 17)).monospacedDigit()
          .contentTransition(.numericText(countsDown: false))
          .animation(reduceMotion || !model.visible ? nil : .easeOut(duration: 0.12), value: turns)
          .lineLimit(1).minimumScaleFactor(0.65)
          .help("按每秒采样的转速估算")
      }
    }.padding(.horizontal, 24).frame(maxWidth: .infinity)
  }

  var body: some View {
    VStack(spacing: 0) {
      ZStack {
        Image(nsImage: bay).resizable().scaledToFill().frame(width: 800, height: 354).offset(y: 6)
        ForEach(0..<2) { side in
          let fan = model.fans[Monitor.displayOrder[side]]
          Rotor(fan: fan, visible: model.visible)
            .frame(width: 212, height: 212).saturation(fan.speed > 0 ? 1 : 0)
            .accessibilityHidden(true)
            .position(x: side == 0 ? 136 : 664, y: 175)
        }
      }.frame(width: 800, height: 354).clipped()
      HStack(spacing: 0) {
        stats(0)
        Rectangle().fill(.white.opacity(0.17)).frame(width: 1, height: 56)
        VStack(spacing: 8) {
          Text("累计使用时间").font(.system(size: 12)).foregroundStyle(.secondary)
          Text(model.usage.display).font(.system(size: 17)).monospacedDigit()
            .lineLimit(1).minimumScaleFactor(0.75).frame(height: 34)
        }.frame(width: 132).help("累计有效监测时间，休眠和退出时暂停")
        Rectangle().fill(.white.opacity(0.17)).frame(width: 1, height: 56)
        stats(1)
      }.frame(height: 96)
    }.frame(width: 800, height: 450).background(night).foregroundStyle(.white)
      .environment(\.colorScheme, .dark).ignoresSafeArea()
  }
}
