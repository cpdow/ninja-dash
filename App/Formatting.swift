import Foundation

/// US units for display. Stored values are always meters and meters per second.
enum Fmt {
    static func miles(_ meters: Double) -> String {
        String(format: "%.1f mi", meters / 1609.344)
    }

    static func mph(_ metersPerSecond: Double) -> String {
        String(format: "%.0f mph", max(0, metersPerSecond) * 2.236936)
    }

    static func feet(_ meters: Double) -> String {
        String(format: "%.0f ft", meters * 3.28084)
    }

    static func duration(_ seconds: TimeInterval) -> String {
        let total = Int(max(0, seconds))
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%d:%02d", m, s)
    }
}
