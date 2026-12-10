import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            RecordView()
                .tabItem { Label("Record", systemImage: "record.circle") }
            RideListView()
                .tabItem { Label("Rides", systemImage: "list.bullet") }
            ContentView()
                .tabItem { Label("Bike", systemImage: "antenna.radiowaves.left.and.right") }
        }
    }
}
