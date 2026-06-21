import SwiftUI

struct FlightSidebar: View {
    @ObservedObject var vm: PlaybackViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(vm.flights) { flight in
                    HStack(spacing: 12) {
                        Circle()
                            .fill(flight.color)
                            .frame(width: 10, height: 10)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(flight.callsign)
                                .font(.headline)
                            Text("\(flight.points.count) точек")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Toggle("", isOn: Binding(
                            get: { flight.isVisible },
                            set: { _ in vm.toggleVisibility(of: flight) }
                        ))
                        .labelsHidden()
                    }
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            vm.removeFlight(flight)
                        } label: {
                            Label("Удалить", systemImage: "trash")
                        }
                    }
                }
            }
            .navigationTitle("Рейсы")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Готово") { dismiss() }
                }
            }
        }
    }
}
