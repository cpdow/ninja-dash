import SwiftUI
import SwiftData
import MapKit
import Charts
import RideCore

struct RideDetailView: View {
    @Bindable var ride: Ride

    @State private var position: MapCameraPosition = .automatic
    @State private var gpxURL: URL?

    private struct SpeedSample: Identifiable {
        let id: Int
        let minutes: Double
        let mph: Double
    }

    private var sortedPoints: [RidePoint] {
        ride.points.sorted { $0.timestamp < $1.timestamp }
    }

    private var coordinates: [CLLocationCoordinate2D] {
        sortedPoints.map { CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude) }
    }

    private var speedSamples: [SpeedSample] {
        let pts = sortedPoints
        guard let t0 = pts.first?.timestamp else { return [] }
        let step = max(1, pts.count / 400)
        return stride(from: 0, to: pts.count, by: step).map { i in
            SpeedSample(
                id: i,
                minutes: pts[i].timestamp.timeIntervalSince(t0) / 60,
                mph: max(0, pts[i].speed) * 2.236936
            )
        }
    }

    var body: some View {
        let coords = coordinates

        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                TextField("Ride name", text: $ride.name)
                    .font(.title2.bold())
                    .textFieldStyle(.roundedBorder)

                if coords.count > 1 {
                    Map(position: $position) {
                        MapPolyline(coordinates: coords).stroke(.orange, lineWidth: 4)
                        if let first = coords.first {
                            Marker("Start", coordinate: first).tint(.green)
                        }
                        if let last = coords.last {
                            Marker("End", coordinate: last).tint(.red)
                        }
                    }
                    .frame(height: 280)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                } else {
                    Text("Not enough GPS points to draw a map.")
                        .foregroundStyle(.secondary)
                }

                Grid(alignment: .leading, horizontalSpacing: 24, verticalSpacing: 12) {
                    GridRow {
                        stat("Distance", Fmt.miles(ride.distanceMeters))
                        stat("Time", Fmt.duration(ride.duration))
                    }
                    GridRow {
                        stat("Moving time", Fmt.duration(ride.movingTime))
                        stat("Avg moving speed", Fmt.mph(ride.movingTime > 0 ? ride.distanceMeters / ride.movingTime : 0))
                    }
                    GridRow {
                        stat("Max speed", Fmt.mph(ride.maxSpeedMps))
                        stat("Points", "\(ride.points.count)")
                    }
                }

                let samples = speedSamples
                if samples.count > 1 {
                    Text("Speed").font(.headline)
                    Chart(samples) { s in
                        LineMark(
                            x: .value("Minutes", s.minutes),
                            y: .value("Speed (mph)", s.mph)
                        )
                    }
                    .chartXAxisLabel("Minutes")
                    .chartYAxisLabel("mph")
                    .frame(height: 180)
                }

                if let gpxURL {
                    ShareLink(item: gpxURL) {
                        Label("Export GPX", systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(.bordered)
                }
            }
            .padding()
        }
        .navigationTitle("Ride")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { fitMap(to: coords) }
        .task { gpxURL = makeGPXFile() }
    }

    private func stat(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value).font(.title3.weight(.semibold)).monospacedDigit()
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
    }

    private func fitMap(to coords: [CLLocationCoordinate2D]) {
        guard coords.count > 1 else { return }
        let polyline = MKPolyline(coordinates: coords, count: coords.count)
        var rect = polyline.boundingMapRect
        guard !rect.isNull, rect.width > 0 || rect.height > 0 else { return }
        rect = rect.insetBy(dx: -rect.width * 0.2 - 200, dy: -rect.height * 0.2 - 200)
        position = .rect(rect)
    }

    private func makeGPXFile() -> URL? {
        let pts = ride.trackPoints
        guard pts.count > 1 else { return nil }
        let xml = GPX.encode(name: ride.name, points: pts)

        let allowed = ride.name.filter { $0.isLetter || $0.isNumber || $0 == " " || $0 == "-" || $0 == "_" }
        let base = allowed.trimmingCharacters(in: .whitespaces)
        let fileName = (base.isEmpty ? "ride" : base) + ".gpx"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        do {
            try xml.write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }
}
