import AppKit
import ImageIO

@MainActor
final class Theme {
  struct Placement: Decodable {
    let x, y, diameter: CGFloat
    let rotor: String
    let wake: String?
    let speedScale, speedOffsetRPM: Double?

    func visualRPM(_ rpm: Double?, defaultScale: Double) -> Double {
      guard let rpm, rpm > 0 else { return 0 }
      return max(0, rpm * (speedScale ?? defaultScale) + (speedOffsetRPM ?? 0))
    }
  }
  struct TapeWindow: Decodable {
    let x, y, width, height, radius, leftDiameter, rightDiameter: CGFloat
    let tape, glass: String
  }
  struct TapeArtwork {
    let frame: TapeWindow
    let tape, glass: NSImage
  }
  struct Manifest: Decodable {
    let tapeWindow: TapeWindow?
    let version: Int
    let name, background: String
    let offsetY: CGFloat?
    let speedScale: Double?
    let colors: [String: String]?
    let left, right: Placement
  }
  struct Wheel {
    let position: Placement
    let image: NSImage
    let wake: NSImage?
  }
  enum Failure: Error { case invalid }
  static let classicURL = Bundle.main.resourceURL!.appendingPathComponent("Classic")
  static let classic = try! Theme(folder: classicURL)
  static let summerURL = Bundle.main.resourceURL!.appendingPathComponent("Summer2000")
  struct Palette {
    let background, primary, secondary, total, time, active, inactive, divider: NSColor
    init(_ values: [String: String]?) throws {
      func color(_ key: String, _ fallback: NSColor) throws -> NSColor {
        guard let raw = values?[key] else { return fallback }
        guard raw.first == "#", raw.count == 7, raw.dropFirst().allSatisfy({ $0.isHexDigit }),
          let hex = UInt32(raw.dropFirst(), radix: 16)
        else { throw Failure.invalid }
        return NSColor(
          srgbRed: CGFloat(hex >> 16) / 255, green: CGFloat((hex >> 8) & 255) / 255,
          blue: CGFloat(hex & 255) / 255, alpha: 1)
      }
      background = try color(
        "background", NSColor(srgbRed: 0.045, green: 0.075, blue: 0.125, alpha: 1))
      primary = try color("primary", .white)
      secondary = try color("secondary", primary.withAlphaComponent(0.6))
      total = try color("total", primary)
      time = try color("time", primary)
      active = try color("active", NSColor(srgbRed: 0.31, green: 0.92, blue: 1, alpha: 1))
      inactive = try color("inactive", .gray)
      divider = try color("divider", primary.withAlphaComponent(0.17))
    }
  }
  let colors: Palette
  let config: Manifest
  let background: NSImage
  let tapeArtwork: TapeArtwork?
  let wheels: [Wheel]
  let id = UUID()

  init(folder: URL) throws {
    let root = folder.resolvingSymlinksInPath().standardizedFileURL
    func file(_ name: String, limit: Int) throws -> URL {
      guard !name.isEmpty, !name.contains("/"), !name.hasPrefix(".") else { throw Failure.invalid }
      let url = root.appendingPathComponent(name)
      let info = try url.resourceValues(forKeys: [
        .isSymbolicLinkKey, .isRegularFileKey, .fileSizeKey,
      ])
      guard info.isSymbolicLink == false, info.isRegularFile == true, let size = info.fileSize,
        size <= limit
      else { throw Failure.invalid }
      return url
    }
    var cache: [String: NSImage] = [:]
    func image(_ name: String) throws -> NSImage {
      if let hit = cache[name] { return hit }
      let url = try file(name, limit: 24 * 1024 * 1024)
      guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
        CGImageSourceGetType(source) as String? == "public.png",
        let props = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
        let w = props[kCGImagePropertyPixelWidth] as? Int,
        let h = props[kCGImagePropertyPixelHeight] as? Int,
        (1...4096).contains(w), (1...4096).contains(h),
        let cg = CGImageSourceCreateImageAtIndex(source, 0, nil)
      else { throw Failure.invalid }
      let result = NSImage(cgImage: cg, size: NSSize(width: w, height: h))
      cache[name] = result
      return result
    }
    let manifest = try JSONDecoder().decode(
      Manifest.self, from: Data(contentsOf: file("theme.json", limit: 65536)))
    guard manifest.version == 1, !manifest.name.isEmpty, manifest.name.count <= 64,
      abs(manifest.offsetY ?? 0) <= 177
    else { throw Failure.invalid }
    guard (0.0001...1).contains(manifest.speedScale ?? 1) else { throw Failure.invalid }
    colors = try Palette(manifest.colors)
    config = manifest
    background = try image(manifest.background)
    if let frame = manifest.tapeWindow {
      guard (1...800).contains(frame.width), (1...354).contains(frame.height),
        (0...800).contains(frame.x), (0...354).contains(frame.y),
        (0...frame.height / 2).contains(frame.radius),
        (1...1600).contains(frame.leftDiameter), (1...1600).contains(frame.rightDiameter)
      else { throw Failure.invalid }
      tapeArtwork = TapeArtwork(
        frame: frame, tape: try image(frame.tape), glass: try image(frame.glass))
    } else {
      tapeArtwork = nil
    }
    wheels = try [manifest.left, manifest.right].map { p in
      guard (0.0001...1).contains(p.speedScale ?? 1), abs(p.speedOffsetRPM ?? 0) <= 600 else {
        throw Failure.invalid
      }
      guard (0...800).contains(p.x), (0...354).contains(p.y), (1...354).contains(p.diameter) else {
        throw Failure.invalid
      }
      return Wheel(position: p, image: try image(p.rotor), wake: try p.wake.map(image))
    }
  }
}
