import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            RecordView()
                .tabItem { Label("Record", systemImage: "record.circle") }
            RideListView()
                .tabItem { Label("Rides", systemImage: "list.bullet") }
            ContentView()
                .tabItem { Label("Dash", systemImage: "antenna.radiowaves.left.and.right") }
        }
    }
}
