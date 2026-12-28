import Foundation
import IOKit

// AppleSMC user client. Only key metadata (9) and byte reads (5).
final class SMC {
  private var port: io_connect_t = 0
  init?() {
    let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSMC"))
    guard service != 0 else { return nil }
    defer { IOObjectRelease(service) }
    guard IOServiceOpen(service, mach_task_self_, 0, &port) == 0 else { return nil }
  }
  deinit { if port != 0 { IOServiceClose(port) } }

  func read(_ key: String) -> Double? {
    guard key.utf8.count == 4 else { return nil }
    // 80-byte SMCKeyData layout, native byte order
    var input = [UInt8](repeating: 0, count: 80)
    input.withUnsafeMutableBytes {
      $0.storeBytes(of: key.utf8.reduce(UInt32(0)) { $0 << 8 | UInt32($1) }, as: UInt32.self)
    }
    func call(_ command: UInt8) -> [UInt8]? {
      input[42] = command
      var output = [UInt8](repeating: 0, count: 80)
      var size = 80
      let status = IOConnectCallStructMethod(port, 2, &input, 80, &output, &size)
      guard status == 0, size == 80, output[40] == 0 else { return nil }
      return output
    }
    guard let info = call(9) else { return nil }
    input[28..<32] = info[28..<32]
    guard let bytes = call(5) else { return nil }
    let type = String(decoding: info[32..<36].reversed(), as: UTF8.self)
    switch type {
    case "ui8 ": return Double(bytes[48])
    case "fpe2": return Double(Int(bytes[48]) * 256 + Int(bytes[49])) / 4
    case "flt ":
      return Double(bytes.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: 48, as: Float.self) })
    default: return nil
    }
  }
}
