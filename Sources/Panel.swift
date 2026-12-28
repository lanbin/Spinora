import SwiftUI

struct Panel: View {
  @ObservedObject var model: Monitor
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  private var colors: Theme.Palette { model.theme.colors }
  private func t(_ key: String) -> String { model.language.text(key) }
  private func stats(_ side: Int) -> some View {
    let id = Monitor.displayOrder[side]
    let fan = model.fans[id]
    let active = fan.speed > 0
    let turns = Int(fan.counter.turns)
    return VStack(spacing: 8) {
      HStack(spacing: 7) {
        Text(side == 0 ? t("left") : t("right")).font(.system(size: 13, weight: .medium))
        Text("F\(id)").font(Numerals.font(12)).foregroundStyle(Color(nsColor: colors.secondary))
        Circle().fill(Color(nsColor: active ? colors.active : colors.inactive)).frame(
          width: 5, height: 5)
        Text(fan.rpm == nil ? t("missing") : active ? t("running") : t("stopped"))
          .foregroundStyle(Color(nsColor: colors.secondary))
        Spacer()
        Text(t("turns")).foregroundStyle(Color(nsColor: colors.secondary))
      }.font(.system(size: 12))
      HStack(alignment: .firstTextBaseline, spacing: 5) {
        Text(fan.rpm.map { String(Int($0.rounded())) } ?? "—")
          .font(Numerals.font(29))
        Text("RPM").font(Numerals.font(12)).foregroundStyle(Color(nsColor: colors.secondary))
        Spacer(minLength: 12)
        RollingTotal(turns: turns, animated: model.visible && !reduceMotion, ink: colors.total).id(
          model.theme.id
        )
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
        Image(nsImage: model.theme.background).resizable().scaledToFill().frame(
          width: 800, height: 354
        ).offset(y: model.theme.config.offsetY ?? 0)
        if let tape = model.theme.tapeArtwork {
          TapeWindowView(artwork: tape, model: model).id(model.theme.id)
            .frame(width: tape.frame.width, height: tape.frame.height)
            .accessibilityHidden(true)
            .position(x: tape.frame.x, y: tape.frame.y)
        }
        ForEach(0..<2) { side in
          let fan = model.fans[Monitor.displayOrder[side]]
          let wheel = model.theme.wheels[side]
          Rotor(
            fan: fan, visible: model.visible, artwork: wheel,
            speedScale: model.theme.config.speedScale ?? 1
          ).id(model.theme.id)
            .frame(width: wheel.position.diameter, height: wheel.position.diameter).saturation(
              fan.speed > 0 ? 1 : 0
            )
            .accessibilityHidden(true)
            .position(x: wheel.position.x, y: wheel.position.y)
        }
      }.frame(width: 800, height: 354).clipped()
        .overlay(alignment: .bottom) {
          if model.simulating || (model.canSimulate && model.fans.allSatisfy { $0.rpm == nil }) {
            Text(t(model.simulating ? "simHelp" : "noFan")).foregroundStyle(.white).font(
              .system(size: 12, weight: .medium)
            )
            .padding(.horizontal, 14).padding(.vertical, 6).background(
              .black.opacity(0.8), in: Capsule()
            ).padding(.bottom, 12)
          }
        }
      HStack(spacing: 0) {
        stats(0)
        Rectangle().fill(Color(nsColor: colors.divider)).frame(width: 1, height: 56)
        VStack(spacing: 8) {
          Text(t(model.simulating ? "simulation" : "time")).font(.system(size: 12)).foregroundStyle(
            Color(nsColor: colors.secondary))
          ZStack(alignment: Alignment(horizontal: .center, vertical: .firstTextBaseline)) {
            // Match the RPM line metrics while keeping the clock centered.
            Text("0").font(Numerals.font(29)).hidden()
            Text(model.usage.display).font(Numerals.font(17)).foregroundStyle(
              Color(nsColor: colors.time)
            )
            .lineLimit(1).minimumScaleFactor(0.75)
          }
        }.frame(width: 132).help(t(model.simulating ? "simHelp" : "timeHelp"))
        Rectangle().fill(Color(nsColor: colors.divider)).frame(width: 1, height: 56)
        stats(1)
      }.frame(height: 96)
    }.frame(width: 800, height: 450).background(Color(nsColor: colors.background)).foregroundStyle(
      Color(nsColor: colors.primary)
    )
    .environment(\.colorScheme, .dark).ignoresSafeArea()
  }
}
