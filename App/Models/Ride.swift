import Foundation
import SwiftData
import RideCore

@Model
final class Ride {
    var name: String = ""
    var startDate: Date = Date.now
    /// nil while recording, or if the app was killed mid-ride (repaired on next launch).
    var endDate: Date?
    var distanceMeters: Double = 0
    var movingTime: TimeInterval = 0
    var maxSpeedMps: Double = 0

    @Relationship(deleteRule: .cascade, inverse: \RidePoint.ride)
    var points: [RidePoint] = []

    init(name: String, startDate: Date = Date.now) {
        self.name = name
        self.startDate = startDate
    }

    /// Points in time order as plain values for RideCore.
    var trackPoints: [TrackPoint] {
        points
            .sorted { $0.timestamp < $1.timestamp }
            .map { $0.trackPoint }
    }

    var duration: TimeInterval {
        (endDate ?? Date.now).timeIntervalSince(startDate)
    }

    func apply(_ stats: RideStats) {
        distanceMeters = stats.distanceMeters
        movingTime = stats.movingTime
        maxSpeedMps = stats.maxSpeedMps
    }
}

@Model
final class RidePoint {
    var timestamp: Date = Date.now
    var latitude: Double = 0
    var longitude: Double = 0
    var altitude: Double = 0
    /// m/s, negative when unknown.
    var speed: Double = -1
    /// Degrees, negative when unknown.
    var course: Double = -1
    var horizontalAccuracy: Double = -1
    var ride: Ride?

    init(_ p: TrackPoint) {
        timestamp = p.time
        latitude = p.latitude
        longitude = p.longitude
        altitude = p.altitude ?? 0
        speed = p.speed ?? -1
        course = p.course ?? -1
        horizontalAccuracy = p.horizontalAccuracy ?? -1
    }

    var trackPoint: TrackPoint {
        TrackPoint(
            time: timestamp,
            latitude: latitude,
            longitude: longitude,
            altitude: altitude,
            speed: speed >= 0 ? speed : nil,
            course: course >= 0 ? course : nil,
            horizontalAccuracy: horizontalAccuracy >= 0 ? horizontalAccuracy : nil
        )
    }
}
