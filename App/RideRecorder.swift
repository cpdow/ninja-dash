import Foundation
import CoreLocation
import SwiftData
import RideCore

/// Records GPS tracks into SwiftData, including with the screen locked.
/// Needs the "location" background mode and "when in use" permission (see project.yml).
final class RideRecorder: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published private(set) var isRecording = false
    @Published private(set) var authorization: CLAuthorizationStatus = .notDetermined
    @Published private(set) var startDate: Date?
    @Published private(set) var liveSpeedMps: Double = 0
    @Published private(set) var liveStats = RideStats()
    @Published private(set) var lastAccuracyMeters: Double?

    /// Samples less accurate than this are ignored.
    private let maxAcceptableAccuracy: CLLocationAccuracy = 50
    private let saveEveryNPoints = 15

    private let manager = CLLocationManager()
    private var context: ModelContext?
    private var ride: Ride?
    private var accumulator = RideStatsAccumulator()
    private var unsavedPoints = 0
    private var startWhenAuthorized = false

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
        manager.distanceFilter = 5
        manager.activityType = .automotiveNavigation
        manager.pausesLocationUpdatesAutomatically = false
        manager.showsBackgroundLocationIndicator = true
        authorization = manager.authorizationStatus
    }

    // MARK: - Setup

    /// Call once with the view's model context. Repairs rides left open by a crash or force-quit.
    func configure(context: ModelContext) {
        guard self.context == nil else { return }
        self.context = context

        let descriptor = FetchDescriptor<Ride>(predicate: #Predicate<Ride> { $0.endDate == nil })
        guard let open = try? context.fetch(descriptor) else { return }
        for interrupted in open where interrupted !== ride {
            let pts = interrupted.trackPoints
            if pts.count < 2 {
                context.delete(interrupted)
            } else {
                interrupted.endDate = pts.last?.time
                interrupted.apply(RideStatsCalculator.compute(pts))
            }
        }
        try? context.save()
    }

    // MARK: - Start / stop

    func start() {
        guard !isRecording else { return }
        switch manager.authorizationStatus {
        case .notDetermined:
            startWhenAuthorized = true
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            begin()
        default:
            break // the record screen explains how to enable location
        }
    }

    private func begin() {
        guard let context else { return }
        let now = Date.now
        let newRide = Ride(name: Self.defaultName(for: now), startDate: now)
        context.insert(newRide)
        try? context.save()

        ride = newRide
        accumulator = RideStatsAccumulator()
        unsavedPoints = 0
        startDate = now
        liveStats = RideStats()
        liveSpeedMps = 0

        manager.allowsBackgroundLocationUpdates = true
        manager.startUpdatingLocation()
        isRecording = true
    }

    func stop() {
        guard isRecording else { return }
        manager.stopUpdatingLocation()
        manager.allowsBackgroundLocationUpdates = false
        isRecording = false

        if let ride, let context {
            let pts = ride.trackPoints
            if pts.count < 2 {
                context.delete(ride) // nothing worth keeping
            } else {
                ride.endDate = Date.now
                ride.apply(RideStatsCalculator.compute(pts))
            }
            try? context.save()
        }
        ride = nil
        startDate = nil
        liveSpeedMps = 0
    }

    // MARK: - CLLocationManagerDelegate

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorization = manager.authorizationStatus
        if startWhenAuthorized, authorization == .authorizedWhenInUse || authorization == .authorizedAlways {
            startWhenAuthorized = false
            begin()
        } else if authorization == .denied || authorization == .restricted {
            startWhenAuthorized = false
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard isRecording, let ride, let context, let began = startDate else { return }

        for loc in locations {
            lastAccuracyMeters = loc.horizontalAccuracy
            guard loc.horizontalAccuracy >= 0, loc.horizontalAccuracy <= maxAcceptableAccuracy else { continue }
            // Skip cached fixes from before the ride started.
            guard loc.timestamp >= began.addingTimeInterval(-2) else { continue }

            let point = TrackPoint(
                time: loc.timestamp,
                latitude: loc.coordinate.latitude,
                longitude: loc.coordinate.longitude,
                altitude: loc.verticalAccuracy >= 0 ? loc.altitude : nil,
                speed: loc.speed >= 0 ? loc.speed : nil,
                course: loc.course >= 0 ? loc.course : nil,
                horizontalAccuracy: loc.horizontalAccuracy
            )

            let row = RidePoint(point)
            row.ride = ride
            context.insert(row)

            accumulator.add(point)
            liveStats = accumulator.stats
            liveSpeedMps = max(0, loc.speed)
            ride.apply(accumulator.stats)

            unsavedPoints += 1
            if unsavedPoints >= saveEveryNPoints {
                try? context.save()
                unsavedPoints = 0
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // Transient errors are common (e.g. no fix in a tunnel). Recording continues.
    }

    private static func defaultName(for date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "MMM d, h:mm a"
        return "Ride \(f.string(from: date))"
    }
}
