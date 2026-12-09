import XCTest
@testable import DashProtocol

final class NavFrameTests: XCTestCase {
    // Example frames from the community protocol notes (Z900); see docs/PROTOCOL.md.
    func testRight250m() {
        let f = NavFrame.encode(maneuver: .right, distance: 250, unit: .meters)
        XCTAssertEqual(f.count, 35)
        XCTAssertEqual(f.hexString, "140800FFFF057000FFFFFFFFFF10FF0571020000FAFFFFFFFFFFFFFFFFFFFFFFFFFFFF")
    }

    func testLeft80m() {
        let f = NavFrame.encode(maneuver: .left, distance: 80, unit: .meters)
        XCTAssertEqual(f.hexString, "140800FFFF057000FFFFFFFFFF10FF057101000050FFFFFFFFFFFFFFFFFFFFFFFFFFFF")
    }

    func testRoundaboutExit2At400m() throws {
        let m = try XCTUnwrap(Maneuver.roundaboutCounterClockwise(exit: 2))
        XCTAssertEqual(m.code, 0x1F)
        let f = NavFrame.encode(maneuver: m, distance: 400, unit: .meters)
        XCTAssertEqual(f.hexString, "140800FFFF057000FFFFFFFFFF10FF05711F000190FFFFFFFFFFFFFFFFFFFFFFFFFFFF")
    }

    func testClear() {
        XCTAssertEqual(
            NavFrame.clear().hexString,
            "140800FFFF057030FFFFFFFFFFF0FF0571FF000000FFFFFFFFFFFFFFFFFFFFFFFFFFFF"
        )
    }

    func testDistanceRounding() {
        XCTAssertEqual(NavFrame.clampAndRound(7), 7)
        XCTAssertEqual(NavFrame.clampAndRound(14), 10)
        XCTAssertEqual(NavFrame.clampAndRound(15), 20)
        XCTAssertEqual(NavFrame.clampAndRound(20_000_000), 9_999_000)
    }

    func testRoundaboutRange() {
        XCTAssertNil(Maneuver.roundaboutCounterClockwise(exit: 0))
        XCTAssertNil(Maneuver.roundaboutCounterClockwise(exit: 13))
        XCTAssertEqual(Maneuver.roundaboutClockwise(exit: 1)?.code, 18)
        XCTAssertEqual(Maneuver.roundaboutCounterClockwise(exit: 12)?.code, 41)
    }

    func testImperialDistance() {
        let (v, u) = NavFrame.dashDistance(meters: 100, imperial: true)
        XCTAssertEqual(u, .feet)
        XCTAssertEqual(v, 328)
    }

    func testCapabilitiesParse() throws {
        var bytes = [UInt8](repeating: 0x00, count: 20)
        bytes[0] = 0x1A
        let ok = try XCTUnwrap(Capabilities.parse(bytes))
        XCTAssertTrue(ok.supportsTurnByTurn)

        bytes[12] = 0xF0
        let no = try XCTUnwrap(Capabilities.parse(bytes))
        XCTAssertFalse(no.supportsTurnByTurn)

        XCTAssertNil(Capabilities.parse([0x1B, 0, 0]))
    }

    func testHexRoundTrip() throws {
        let b = try XCTUnwrap(Hex.bytes("1A 00 00"))
        XCTAssertEqual(b, [0x1A, 0, 0])
        XCTAssertNil(Hex.bytes("1A0"))
        XCTAssertNil(Hex.bytes("ZZ"))
    }
}
