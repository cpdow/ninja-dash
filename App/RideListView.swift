import SwiftUI
import SwiftData

struct RideListView: View {
    @Query(sort: \Ride.startDate, order: .reverse) private var rides: [Ride]
    @Environment(\.modelContext) private var context

    var body: some View {
        NavigationStack {
            List {
                ForEach(rides) { ride in
                    NavigationLink(value: ride) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(ride.name).font(.headline)
                            HStack(spacing: 12) {
                                if ride.endDate == nil {
                                    Text("Recording…").foregroundStyle(.orange)
                                } else {
                                    Text(Fmt.miles(ride.distanceMeters))
                                    Text(Fmt.duration(ride.duration))
                                }
                            }
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        }
                    }
                }
                .onDelete { offsets in
                    for index in offsets { context.delete(rides[index]) }
                    try? context.save()
                }
            }
            .overlay {
                if rides.isEmpty {
                    ContentUnavailableView(
                        "No rides yet",
                        systemImage: "map",
                        description: Text("Recorded rides will show up here.")
                    )
                }
            }
            .navigationDestination(for: Ride.self) { ride in
                RideDetailView(ride: ride)
            }
            .navigationTitle("Rides")
        }
    }
}
