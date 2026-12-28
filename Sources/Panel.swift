import SwiftUI

private let ice = Color(red: 0.31, green: 0.92, blue: 1)
private let night = Color(red: 0.045, green: 0.075, blue: 0.125)
private let bay = NSImage(contentsOf: Bundle.main.url(forResource: "Bay", withExtension: "png")!)!

struct Panel: View {
  @ObservedObject var model: Monitor
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  private func t(_ key: String) -> String { model.language.text(key) }
  private func stats(_ side: Int) -> some View {
    let id = Monitor.displayOrder[side]
    let fan = model.fans[id]
    let active = fan.speed > 0
    let turns = Int(fan.counter.turns)
    return VStack(spacing: 8) {
      HStack(spacing: 7) {
        Text(side == 0 ? t("left") : t("right")).font(.system(size: 13, weight: .medium))
        Text("F\(id)").font(Numerals.font(12)).foregroundStyle(.secondary)
        Circle().fill(active ? ice : .gray).frame(width: 5, height: 5)
        Text(fan.rpm == nil ? t("missing") : active ? t("running") : t("stopped"))
          .foregroundStyle(.secondary)
        Spacer()
        Text(t("turns")).foregroundStyle(.secondary)
      }.font(.system(size: 12))
      HStack(alignment: .firstTextBaseline, spacing: 5) {
        Text(fan.rpm.map { String(Int($0.rounded())) } ?? "—")
          .font(Numerals.font(29))
        Text("RPM").font(Numerals.font(12)).foregroundStyle(.secondary)
        Spacer(minLength: 12)
        RollingTotal(turns: turns, animated: model.visible && !reduceMotion)
          .frame(width: 144, height: 18)
          .alignmentGuide(.firstTextBaseline) { _ in 14.5 }
          .accessibilityElement()
          .accessibilityLabel(t("turns") + " " + turns.formatted())
          .help(t("estimate"))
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
          Text(t("time")).font(.system(size: 12)).foregroundStyle(.secondary)
          ZStack(alignment: Alignment(horizontal: .center, vertical: .firstTextBaseline)) {
            // Match the RPM line metrics while keeping the clock centered.
            Text("0").font(Numerals.font(29)).hidden()
            Text(model.usage.display).font(Numerals.font(17))
              .lineLimit(1).minimumScaleFactor(0.75)
          }
        }.frame(width: 132).help(t("timeHelp"))
        Rectangle().fill(.white.opacity(0.17)).frame(width: 1, height: 56)
        stats(1)
      }.frame(height: 96)
    }.frame(width: 800, height: 450).background(night).foregroundStyle(.white)
      .environment(\.colorScheme, .dark).ignoresSafeArea()
  }
}
