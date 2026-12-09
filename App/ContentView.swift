import SwiftUI
import UIKit
import DashProtocol

struct ContentView: View {
    @EnvironmentObject var ble: BLEManager

    private struct ManeuverChoice: Identifiable, Hashable {
        let id: String
        let maneuver: Maneuver
        var name: String { maneuver.name }
    }

    private let choices: [ManeuverChoice] = {
        var list: [Maneuver] = [
            .straight, .left, .right, .sharpLeft, .sharpRight, .slightLeft, .slightRight,
            .uTurnLeft, .uTurnRight, .forkLeft, .forkRight, .rampOffRight, .mergeRight,
        ]
        for exit in 1...3 {
            if let m = Maneuver.roundaboutCounterClockwise(exit: exit) { list.append(m) }
        }
        list.append(.destination)
        return list.map { ManeuverChoice(id: "\($0.code)", maneuver: $0) }
    }()

    @State private var selection = "2"
    @State private var distance: Double = 250
    @State private var imperial = false

    private var selectedManeuver: Maneuver {
        choices.first { $0.id == selection }?.maneuver ?? .right
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Label("Bike stationary only. Experimental, unofficial, use at your own risk.", systemImage: "exclamationmark.triangle")
                        .font(.footnote)
                        .foregroundStyle(.orange)
                }

                Section("Connection") {
                    LabeledContent("Phone Bluetooth", value: ble.bluetoothState == .poweredOn ? "On" : "Not ready")
                    LabeledContent("Link", value: ble.linkState.rawValue)
                    if let name = ble.connectedName { LabeledContent("Bike", value: name) }

                    HStack {
                        Button("Scan") { ble.startScan() }
                        Spacer()
                        Button("Disconnect", role: .destructive) { ble.disconnect() }
                            .disabled(ble.linkState != .ready)
                    }
                    .buttonStyle(.bordered)
                }

                if !ble.bikes.isEmpty && ble.linkState != .ready {
                    Section("Found") {
                        ForEach(ble.bikes) { bike in
                            Button {
                                ble.connect(bike)
                            } label: {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(bike.name)
                                        Text(bike.advertisesKnownService ? "advertises a known Kawasaki service" : "no known service advertised")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text("\(bike.rssi) dBm").font(.caption).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }

                Section("Step 1: capabilities") {
                    Button("Request capabilities") { ble.requestCapabilities() }
                        .disabled(ble.linkState != .ready)
                    if let caps = ble.capabilities {
                        Text("Turn-by-turn: \(caps.supportsTurnByTurn ? "supported" : "not supported")")
                        Text(caps.raw.hexString)
                            .font(.system(.caption, design: .monospaced))
                            .textSelection(.enabled)
                        Text("\(caps.raw.count) bytes")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Button("Copy reply") { UIPasteboard.general.string = caps.raw.hexString }
                    }
                }

                Section("Step 2: one test frame") {
                    Picker("Maneuver", selection: $selection) {
                        ForEach(choices) { Text($0.name).tag($0.id) }
                    }
                    VStack(alignment: .leading) {
                        Text("Distance: \(Int(distance)) m")
                        Slider(value: $distance, in: 0...2000, step: 10)
                    }
                    Toggle("Send in feet", isOn: $imperial)

                    Button("Send to dash") {
                        let (value, unit) = NavFrame.dashDistance(meters: distance, imperial: imperial)
                        ble.sendNav(maneuver: selectedManeuver, distance: value, unit: unit)
                    }
                    .disabled(ble.linkState != .ready)

                    Button("Clear dash") { ble.sendClear() }
                        .disabled(ble.linkState != .ready)
                }

                Section("Log") {
                    ForEach(Array(ble.log.enumerated()), id: \.offset) { _, line in
                        Text(line)
                            .font(.system(.caption2, design: .monospaced))
                            .textSelection(.enabled)
                    }
                    if !ble.log.isEmpty {
                        Button {
                            UIPasteboard.general.string = ble.log.joined(separator: "\n")
                        } label: {
                            Label("Copy log", systemImage: "doc.on.doc")
                        }
                        ShareLink(item: ble.log.joined(separator: "\n")) {
                            Label("Share log", systemImage: "square.and.arrow.up")
                        }
                        Button("Clear log", role: .destructive) { ble.clearLog() }
                    }
                }
            }
            .navigationTitle("Ninja Dash")
        }
    }
}
