import Foundation

public extension Sequence where Element == UInt8 {
    var hexString: String {
        map { String(format: "%02X", $0) }.joined()
    }
}

public enum Hex {
    /// Parses a hex string, ignoring spaces. Returns nil for odd length or bad characters.
    public static func bytes(_ string: String) -> [UInt8]? {
        let chars = Array(string.filter { !$0.isWhitespace })
        guard chars.count % 2 == 0 else { return nil }
        var out: [UInt8] = []
        out.reserveCapacity(chars.count / 2)
        var i = 0
        while i < chars.count {
            guard let b = UInt8(String(chars[i...i + 1]), radix: 16) else { return nil }
            out.append(b)
            i += 2
        }
        return out
    }
}
