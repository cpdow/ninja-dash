import Foundation

/// A turn-by-turn maneuver code as understood by Kawasaki's BLE5 TFT meters.
///
/// Codes come from community protocol notes for the Z900 (2025+). They are NOT yet
/// verified on the Ninja 500 SE. See docs/PROTOCOL.md.
public struct Maneuver: Equatable, Hashable, Sendable {
    public let code: UInt8

    public init(code: UInt8) { self.code = code }

    public static let straight = Maneuver(code: 0)
    public static let left = Maneuver(code: 1)
    public static let right = Maneuver(code: 2)
    public static let sharpLeft = Maneuver(code: 3)
    public static let sharpRight = Maneuver(code: 4)
    public static let slightLeft = Maneuver(code: 5)
    public static let slightRight = Maneuver(code: 6)
    public static let uTurnLeft = Maneuver(code: 7)
    public static let uTurnRight = Maneuver(code: 8)
    public static let forkLeft = Maneuver(code: 9)
    public static let forkRight = Maneuver(code: 10)
    public static let forkMiddle = Maneuver(code: 11)
    public static let rampOnLeft = Maneuver(code: 12)
    public static let rampOnRight = Maneuver(code: 13)
    public static let rampOffLeft = Maneuver(code: 14)
    public static let rampOffRight = Maneuver(code: 15)
    public static let mergeLeft = Maneuver(code: 16)
    public static let mergeRight = Maneuver(code: 17)
    public static let departure = Maneuver(code: 42)
    public static let destination = Maneuver(code: 43)
    /// "Nothing to show"; used with the clear frame.
    public static let none = Maneuver(code: 0xFF)

    /// Roundabout where traffic circulates clockwise (left-hand traffic countries). Exit 1...12.
    public static func roundaboutClockwise(exit: Int) -> Maneuver? {
        guard (1...12).contains(exit) else { return nil }
        return Maneuver(code: UInt8(18 + exit - 1))
    }

    /// Roundabout where traffic circulates counter-clockwise (right-hand traffic, e.g. USA). Exit 1...12.
    public static func roundaboutCounterClockwise(exit: Int) -> Maneuver? {
        guard (1...12).contains(exit) else { return nil }
        return Maneuver(code: UInt8(30 + exit - 1))
    }

    public var name: String {
        switch code {
        case 0: return "Straight"
        case 1: return "Left"
        case 2: return "Right"
        case 3: return "Sharp left"
        case 4: return "Sharp right"
        case 5: return "Slight left"
        case 6: return "Slight right"
        case 7: return "U-turn left"
        case 8: return "U-turn right"
        case 9: return "Fork left"
        case 10: return "Fork right"
        case 11: return "Fork middle"
        case 12: return "Ramp on (left)"
        case 13: return "Ramp on (right)"
        case 14: return "Exit ramp (left)"
        case 15: return "Exit ramp (right)"
        case 16: return "Merge left"
        case 17: return "Merge right"
        case 18...29: return "Roundabout CW, exit \(Int(code) - 17)"
        case 30...41: return "Roundabout CCW, exit \(Int(code) - 29)"
        case 42: return "Departure"
        case 43: return "Destination"
        case 0xFF: return "None"
        default: return "Unknown (\(code))"
        }
    }
}

public enum NavFlag: UInt8, Sendable {
    case navigating = 0
    /// Documented as having no visible effect on a Z900 dash.
    case rerouting = 1
    /// Documented as having no visible effect on a Z900 dash.
    case arrived = 2
    case noNavigation = 3
    case notAvailable = 15
}

public enum DistanceUnit: UInt8, Sendable, CaseIterable {
    case kilometers = 0
    case meters = 1
    case miles = 2
    case feet = 3
    case yards = 4
    case notAvailable = 15

    public var label: String {
        switch self {
        case .kilometers: return "km"
        case .meters: return "m"
        case .miles: return "mi"
        case .feet: return "ft"
        case .yards: return "yd"
        case .notAvailable: return "n/a"
        }
    }
}
