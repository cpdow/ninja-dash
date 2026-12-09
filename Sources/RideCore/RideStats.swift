import Foundation

public struct RideStats: Equatable, Sendable {
    /// Speed above which the bike counts as moving, in m/s (about 2.2 mph).
    public static let movingThresholdMps = 1.0
    /// Gaps between samples longer than this don't count fully toward moving time.
    public static let maxGapSeconds: TimeInterval = 10

    public var distanceMeters: Double
    public var duration: TimeInterval
    public var movingTime: TimeInterval
    public var maxSpeedMps: Double

    public init(distanceMeters: Double = 0, duration: TimeInterval = 0, movingTime: TimeInterval = 0, maxSpeedMps: Double = 0) {
        self.distanceMeters = distanceMeters
        self.duration = duration
        self.movingTime = movingTime
        self.maxSpeedMps = maxSpeedMps
    }

    public var averageMovingSpeedMps: Double {
        movingTime > 0 ? distanceMeters / movingTime : 0
    }
}

/// Builds ride stats one point at a time, so a live recording and a finished ride use the same math.
public struct RideStatsAccumulator: Sendable {
    public private(set) var stats = RideStats()
    private var first: TrackPoint?
    private var last: TrackPoint?

    public init() {}

    public mutating func add(_ point: TrackPoint) {
        if first == nil { first = point }

        if let previous = last {
            let dt = point.time.timeIntervalSince(previous.time)
            if dt > 0 {
                let d = Geo.distance(from: previous, to: point)
                stats.distanceMeters += d

                let reported = point.speed.flatMap { $0 >= 0 ? $0 : nil }
                let speed = reported ?? (d / dt)
                if speed > RideStats.movingThresholdMps {
                    stats.movingTime += min(dt, RideStats.maxGapSeconds)
                }
                stats.maxSpeedMps = max(stats.maxSpeedMps, speed)
            }
        } else if let s = point.speed, s >= 0 {
            stats.maxSpeedMps = max(stats.maxSpeedMps, s)
        }

        if let start = first {
            stats.duration = max(0, point.time.timeIntervalSince(start.time))
        }
        last = point
    }
}

public enum RideStatsCalculator {
    /// Stats for a whole track. Points must be in time order.
    public static func compute(_ points: [TrackPoint]) -> RideStats {
        var acc = RideStatsAccumulator()
        for p in points { acc.add(p) }
        return acc.stats
    }
}
