import SwiftUI

struct RollingTotal: NSViewRepresentable {
  let turns: Int
  let animated: Bool
  let ink: NSColor

  final class Display: NSView {
    // Index from the right so a carry never shifts existing columns.
    private var columns: [CALayer] = []
    private var lastTotal: Int?
    private var pointSize: CGFloat = 14
    var ink: NSColor = .white
    private var glyphs: [String: CGImage] = [:]

    override init(frame: NSRect) {
      super.init(frame: frame)
      wantsLayer = true
      layer?.masksToBounds = true
    }
    required init?(coder: NSCoder) { nil }

    // The final cell is blank for digits that only appear after a carry.
    private func strip(_ char: Character, font: NSFont, width: CGFloat) -> CGImage {
      let key = "\(font.pointSize)-" + (char.isNumber ? "digits" : String(char))
      if let cached = glyphs[key] { return cached }
      let image = NSImage(size: NSSize(width: width * 11, height: 18))
      image.lockFocus()
      let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: ink]
      for i in 0..<10 {
        let text = char.isNumber ? String(i) : String(char)
        let size = text.size(withAttributes: attrs)
        text.draw(
          at: NSPoint(x: CGFloat(i) * width + (width - size.width) / 2, y: (18 - size.height) / 2),
          withAttributes: attrs)
      }
      image.unlockFocus()
      let result = image.cgImage(forProposedRect: nil, context: nil, hints: nil)!
      glyphs[key] = result
      return result
    }

    private func cell(_ i: Int) -> CGRect {
      CGRect(x: CGFloat(i) / 11, y: 0, width: 1.0 / 11, height: 1)
    }

    func update(_ turns: Int, animated: Bool) {
      let start = lastTotal ?? turns
      if !animated { columns.forEach { $0.removeAnimation(forKey: "count") } }
      guard lastTotal != turns else { return }
      lastTotal = turns
      let next = Array(turns.formatted().reversed())
      let size: CGFloat = next.count <= 17 ? 14 : 12
      let font =
        NSFont(name: Numerals.name, size: size)
        ?? NSFont.monospacedDigitSystemFont(ofSize: size, weight: .regular)
      CATransaction.begin()
      CATransaction.setDisableActions(true)
      defer { CATransaction.commit() }
      while columns.count < next.count {
        let column = CALayer()
        layer?.addSublayer(column)
        columns.append(column)
      }
      while columns.count > next.count { columns.removeLast().removeFromSuperlayer() }
      // Replay only confirmed turns. Core Animation handles the frames between polls.
      let delta = turns - start
      let replay = animated && (1...750).contains(delta) && size == pointSize
      var place = 1
      var x: CGFloat = 144
      for (index, char) in next.enumerated() {
        let width: CGFloat = char.isNumber ? (size == 14 ? 9 : 8) : 4
        x -= width
        let column = columns[index]
        column.frame = CGRect(x: x, y: 0, width: width, height: 18)
        column.removeAnimation(forKey: "count")
        column.contents = strip(char, font: font, width: width)
        column.contentsRect = cell(char.wholeNumberValue ?? 0)
        defer { if char.isNumber && place <= Int.max / 10 { place *= 10 } }
        guard replay, start / place != turns / place else { continue }
        // New leading digits and separators stay invisible until the carry.
        let first = start / place
        let last = turns / place
        var values: [NSValue] = []
        var times: [NSNumber] = []
        for value in first...last {
          let index = value == 0 && place > 1 ? 10 : (char.isNumber ? value % 10 : 0)
          values.append(NSValue(rect: cell(index)))
          let offset = max(0, value * place - start)
          times.append(NSNumber(value: Double(offset) / Double(delta + 1)))
        }
        let count = CAKeyframeAnimation(keyPath: "contentsRect")
        count.calculationMode = .discrete
        count.values = values
        count.keyTimes = times
        count.duration = 1
        column.add(count, forKey: "count")
      }
      pointSize = size
    }
  }

  func makeNSView(context: Context) -> Display {
    let display = Display(frame: NSRect(x: 0, y: 0, width: 144, height: 18))
    display.ink = ink
    return display
  }
  func updateNSView(_ view: Display, context: Context) {
    view.update(turns, animated: animated)
  }
}
