import SwiftUI

enum Language: String, CaseIterable {
  case system
  case english = "en"
  case simplified = "zh-Hans"
  case traditional = "zh-Hant"
  case japanese = "ja"

  var bundle: Bundle {
    guard self != .system, let path = Bundle.main.path(forResource: rawValue, ofType: "lproj")
    else { return .main }
    return Bundle(path: path) ?? .main
  }
  func text(_ key: String) -> String {
    bundle.localizedString(forKey: key, value: nil, table: nil)
  }
  var name: String {
    switch self {
    case .system: return text("system")
    case .english: return "English"
    case .simplified: return "简体中文"
    case .traditional: return "繁體中文"
    case .japanese: return "日本語"
    }
  }
}

enum Numerals {
  static let name: String = {
    if let url = Bundle.main.url(forResource: "72-Regular", withExtension: "ttf") {
      CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    }
    return "72W01-Regular"
  }()
  static func font(_ size: CGFloat) -> Font { .custom(name, fixedSize: size) }
}
