import Foundation

/// Reply to the capabilities request (`1A 00 00`).
///
/// The interpretation follows community notes for the Z900 and has not been checked
/// against a Ninja 500. Always keep and compare the raw bytes.
public struct Capabilities: Equatable, Sendable {
    public static let request: [UInt8] = [0x1A, 0x00, 0x00]

    public let raw: [UInt8]
    public let supportsTurnByTurn: Bool
    public let supportsStatusIcons: Bool

    public static func parse(_ bytes: [UInt8]) -> Capabilities? {
        guard bytes.first == 0x1A, bytes.count > 13 else { return nil }

        // Turn-by-turn is supported unless the high nibble of byte 12 is 0xF.
        let tbt = (bytes[12] >> 4) != 0x0F

        // Status icons are unsupported only if byte 11's low nibble is 0xF and all four
        // 2-bit fields in bytes 12-13 are 3.
        let iconsUnsupported =
            (bytes[11] & 0x0F) == 0x0F
            && ((bytes[12] >> 2) & 0x3) == 0x3
            && (bytes[12] & 0x3) == 0x3
            && ((bytes[13] >> 6) & 0x3) == 0x3
            && ((bytes[13] >> 4) & 0x3) == 0x3

        return Capabilities(raw: bytes, supportsTurnByTurn: tbt, supportsStatusIcons: !iconsUnsupported)
    }
}
