import Foundation

/// Builds the 35-byte turn-by-turn frame for BLE5 Kawasaki meters.
///
/// Layout (index: meaning):
///   0-4   14 08 00 FF FF          header
///   5-7   05 70 (flag << 4)       navigation flag
///   8-12  FF x5
///   13    (unit << 4)             distance unit
///   14    FF
///   15-17 05 71 turn              maneuver code
///   18-20 distance, 24-bit big-endian, in the unit above
///   21-24 FF x4
///   25-34 FF x10
public enum NavFrame {
    public static let length = 35
    public static let maxDistance: UInt32 = 9_999_000

    public static func encode(
        flag: NavFlag = .navigating,
        maneuver: Maneuver,
        distance: UInt32,
        unit: DistanceUnit
    ) -> [UInt8] {
        var f = [UInt8](repeating: 0xFF, count: length)
        f[0] = 0x14; f[1] = 0x08; f[2] = 0x00
        f[5] = 0x05; f[6] = 0x70; f[7] = flag.rawValue << 4
        f[13] = unit.rawValue << 4
        f[15] = 0x05; f[16] = 0x71; f[17] = maneuver.code

        let d = clampAndRound(distance)
        f[18] = UInt8((d >> 16) & 0xFF)
        f[19] = UInt8((d >> 8) & 0xFF)
        f[20] = UInt8(d & 0xFF)
        return f
    }

    /// Frame that clears the navigation display.
    public static func clear() -> [UInt8] {
        encode(flag: .noNavigation, maneuver: .none, distance: 0, unit: .notAvailable)
    }

    /// Distances of 10 or more are rounded to the nearest 10, as the stock app does.
    static func clampAndRound(_ distance: UInt32) -> UInt32 {
        let capped = min(distance, maxDistance)
        guard capped >= 10 else { return capped }
        return ((capped + 5) / 10) * 10
    }

    /// Converts meters to the value and unit to send. The stock app sends meters for metric
    /// and feet/yards for imperial; the meter is believed to format km/mi itself (unverified).
    public static func dashDistance(meters: Double, imperial: Bool) -> (UInt32, DistanceUnit) {
        let clamped = max(0, meters)
        if imperial {
            return (UInt32(min(clamped * 3.28084, Double(maxDistance)).rounded()), .feet)
        }
        return (UInt32(min(clamped, Double(maxDistance)).rounded()), .meters)
    }
}
