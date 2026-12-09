import XCTest
@testable import RideCore

final class RideCoreTests: XCTestCase {
    private let t0 = Date(timeIntervalSince1970: 1_800_000_000)

    private func point(_ seconds: Double, lon: Double, speed: Double? = nil) -> TrackPoint {
        TrackPoint(time: t0.addingTimeInterval(seconds), latitude: 0, longitude: lon, speed: speed)
    }

    func testHaversineOneDegreeAtEquator() {
        let a = point(0, lon: 0)
        let b = point(1, lon: 1)
        XCTAssertEqual(Geo.distance(from: a, to: b), 111_195, accuracy: 100)
    }

    func testDistanceToSelfIsZero() {
        let a = point(0, lon: 5)
        XCTAssertEqual(Geo.distance(from: a, to: a), 0, accuracy: 0.001)
    }

    func testStatsFromPositionsOnly() {
        // 0.001 degrees of longitude is about 111.2 m; one second apart.
        let pts = [point(0, lon: 0), point(1, lon: 0.001), point(2, lon: 0.002)]
        let s = RideStatsCalculator.compute(pts)
        XCTAssertEqual(s.distanceMeters, 222.4, accuracy: 1)
        XCTAssertEqual(s.duration, 2, accuracy: 0.001)
        XCTAssertEqual(s.movingTime, 2, accuracy: 0.001)
        XCTAssertEqual(s.maxSpeedMps, 111.2, accuracy: 1)
    }

    func testReportedSpeedIsPreferredAndStationaryDoesNotCountAsMoving() {
        let pts = [
            point(0, lon: 0, speed: 0),
            point(1, lon: 0.00001, speed: 0.2),   // stationary
            point(2, lon: 0.0003, speed: 20),     // moving
        ]
        let s = RideStatsCalculator.compute(pts)
        XCTAssertEqual(s.maxSpeedMps, 20, accuracy: 0.001)
        XCTAssertEqual(s.movingTime, 1, accuracy: 0.001)
    }

    func testLongGapIsCapped() {
        let pts = [point(0, lon: 0, speed: 10), point(60, lon: 0.01, speed: 10)]
        let s = RideStatsCalculator.compute(pts)
        XCTAssertEqual(s.movingTime, RideStats.maxGapSeconds, accuracy: 0.001)
    }

    func testEmptyAndSinglePoint() {
        XCTAssertEqual(RideStatsCalculator.compute([]), RideStats())
        let s = RideStatsCalculator.compute([point(0, lon: 0, speed: 5)])
        XCTAssertEqual(s.distanceMeters, 0)
        XCTAssertEqual(s.maxSpeedMps, 5, accuracy: 0.001)
    }

    func testGPXStructureAndEscaping() {
        let pts = [
            TrackPoint(time: t0, latitude: 42.9956, longitude: -71.4548, altitude: 55.04),
            TrackPoint(time: t0.addingTimeInterval(5), latitude: 42.9957, longitude: -71.4549),
        ]
        let xml = GPX.encode(name: "Sunday <ride> & more", points: pts)
        XCTAssertTrue(xml.hasPrefix("<?xml version=\"1.0\""))
        XCTAssertTrue(xml.contains("<name>Sunday &lt;ride&gt; &amp; more</name>"))
        XCTAssertTrue(xml.contains("<trkpt lat=\"42.9956000\" lon=\"-71.4548000\">"))
        XCTAssertTrue(xml.contains("<ele>55.0</ele>"))
        XCTAssertTrue(xml.contains("<time>2027-01-15T08:00:00Z</time>"))
        XCTAssertEqual(xml.components(separatedBy: "<trkpt").count - 1, 2)
        XCTAssertTrue(xml.hasSuffix("</gpx>\n"))
    }
}
