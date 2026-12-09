import SwiftUI
import SwiftData
import UIKit

struct RecordView: View {
    @EnvironmentObject var recorder: RideRecorder
    @Environment(\.modelContext) private var context

    private var locationDenied: Bool {
        recorder.authorization == .denied || recorder.authorization == .restricted
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 28) {
                if locationDenied {
                    VStack(spacing: 8) {
                        Label("Location access is off", systemImage: "location.slash")
                            .font(.headline)
                        Text("Ride recording needs location. Turn it on for this app in Settings.")
                            .font(.footnote)
                            .multilineTextAlignment(.center)
                        Button("Open Settings") {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding()
                    .background(.orange.opacity(0.15), in: RoundedRectangle(cornerRadius: 12))
                }

                VStack(spacing: 4) {
                    Text(Fmt.mph(recorder.liveSpeedMps))
                        .font(.system(size: 64, weight: .bold, design: .rounded))
                        .monospacedDigit()
                    Text("speed").font(.caption).foregroundStyle(.secondary)
                }

                Grid(horizontalSpacing: 24, verticalSpacing: 16) {
                    GridRow {
                        stat("Distance", Fmt.miles(recorder.liveStats.distanceMeters))
                        stat("Max speed", Fmt.mph(recorder.liveStats.maxSpeedMps))
                    }
                    GridRow {
                        elapsedStat
                        stat("GPS accuracy", recorder.lastAccuracyMeters.map { Fmt.feet($0) } ?? "–")
                    }
                }

                Spacer()

                Button {
                    if recorder.isRecording { recorder.stop() } else { recorder.start() }
                } label: {
                    Text(recorder.isRecording ? "Stop ride" : "Start ride")
                        .font(.title3.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .buttonStyle(.borderedProminent)
                .tint(recorder.isRecording ? .red : .green)
                .disabled(locationDenied)

                Text("Start the ride before you set off, and don't handle the phone while riding.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding()
            .navigationTitle("Record")
            .onAppear { recorder.configure(context: context) }
        }
    }

    private var elapsedStat: some View {
        VStack(spacing: 2) {
            if let start = recorder.startDate {
                TimelineView(.periodic(from: .now, by: 1)) { timeline in
                    Text(Fmt.duration(timeline.date.timeIntervalSince(start)))
                        .font(.title2.weight(.semibold))
                        .monospacedDigit()
                }
            } else {
                Text("0:00").font(.title2.weight(.semibold)).monospacedDigit()
            }
            Text("Time").font(.caption).foregroundStyle(.secondary)
        }
    }

    private func stat(_ label: String, _ value: String) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.title2.weight(.semibold)).monospacedDigit()
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
    }
}
