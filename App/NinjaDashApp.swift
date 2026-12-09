import SwiftUI
import SwiftData

@main
struct NinjaDashApp: App {
    @StateObject private var ble = BLEManager()
    @StateObject private var recorder = RideRecorder()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(ble)
                .environmentObject(recorder)
        }
        .modelContainer(for: [Ride.self, RidePoint.self])
    }
}
