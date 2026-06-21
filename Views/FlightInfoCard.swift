import SwiftUI

struct FlightInfoCard: View {
    @ObservedObject var vm: PlaybackViewModel

    var body: some View {
        if let p = vm.currentPoint {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(p.callsign)
                        .font(.headline.monospaced())
                        .foregroundStyle(.cyan)
                    Spacer()
                    Text(p.utc)
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 20) {
                    Metric(label: "LAT", value: String(format: "%.4f°", p.coordinate.latitude))
                    Metric(label: "LON", value: String(format: "%.4f°", p.coordinate.longitude))
                    Spacer()
                }
                HStack(spacing: 20) {
                    Metric(label: "ALT", value: String(format: "%.0f м", p.altitudeMeters))
                    Metric(label: "SPD", value: String(format: "%.0f км/ч", p.speedKmh))
                    Metric(label: "HDG", value: String(format: "%.0f°", p.heading))
                    Spacer()
                }
            }
            .padding(12)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }
}

private struct Metric: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.caption.monospaced())
        }
    }
}
