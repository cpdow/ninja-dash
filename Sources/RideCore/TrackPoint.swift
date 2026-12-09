import Foundation

/// One recorded GPS sample. Plain Foundation types so the logic can be tested without CoreLocation.
public struct TrackPoint: Equatable, Sendable {
    public var time: Date
    public var latitude: Double
    public var longitude: Double
    /// Meters above sea level, if known.
    public var altitude: Double?
    /// Meters per second, if the GPS reported a valid speed.
    public var speed: Double?
    /// Degrees from true north, if known.
    public var course: Double?
    /// Meters, if known.
    public var horizontalAccuracy: Double?

    public init(
        time: Date,
        latitude: Double,
        longitude: Double,
        altitude: Double? = nil,
        speed: Double? = nil,
        course: Double? = nil,
        horizontalAccuracy: Double? = nil
    ) {
        self.time = time
        self.latitude = latitude
        self.longitude = longitude
        self.altitude = altitude
        self.speed = speed
        self.course = course
        self.horizontalAccuracy = horizontalAccuracy
    }
}

public enum Geo {
    public static let earthRadiusMeters = 6_371_000.0

    /// Great-circle (haversine) distance in meters.
    public static func distance(from a: TrackPoint, to b: TrackPoint) -> Double {
        let lat1 = a.latitude * Double.pi / 180
        let lat2 = b.latitude * Double.pi / 180
        let dLat = lat2 - lat1
        let dLon = (b.longitude - a.longitude) * Double.pi / 180
        let h = sin(dLat / 2) * sin(dLat / 2) + cos(lat1) * cos(lat2) * sin(dLon / 2) * sin(dLon / 2)
        return 2 * earthRadiusMeters * asin(min(1, sqrt(h)))
    }
}
