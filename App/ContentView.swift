import SwiftUI
import UIKit
import DashProtocol

/// The Bike tab: connection status plus a collapsed diagnostics section.
/// Navigation testing was removed after the Ninja 500 SE dash turned out not to support it
/// (see docs/EXPERIMENTS.md); the frame encoder remains in DashProtocol.
struct ContentView: View {
    @EnvironmentObject var ble: BLEManager

    var body: some View {
        NavigationStack {
            List {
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
                                    Text(bike.name)
                                    Spacer()
                                    Text("\(bike.rssi) dBm").font(.caption).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }

                Section {
                    DisclosureGroup("Diagnostics") {
                        Button("Request capabilities") { ble.requestCapabilities() }
                            .disabled(ble.linkState != .ready)
                        if let caps = ble.capabilities {
                            Text(caps.raw.hexString)
                                .font(.system(.caption, design: .monospaced))
                                .textSelection(.enabled)
                            Button("Copy reply") { UIPasteboard.general.string = caps.raw.hexString }
                        }

                        if !ble.log.isEmpty {
                            ForEach(Array(ble.log.enumerated()), id: \.offset) { _, line in
                                Text(line)
                                    .font(.system(.caption2, design: .monospaced))
                                    .textSelection(.enabled)
                            }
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
            }
            .navigationTitle("Bike")
        }
    }
}
