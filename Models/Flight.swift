import SwiftUI

struct Flight: Identifiable {
    let id: UUID
    let callsign: String
    let points: [FlightPoint]
    var isVisible: Bool = true
    let color: Color

    static let palette: [Color] = [.cyan, .orange, .green, .yellow, .pink, .purple]
}
