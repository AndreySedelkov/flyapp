import Foundation
import CoreLocation

enum CSVParser {
    static func parse(content: String) -> [FlightPoint]? {
        let lines = content.components(separatedBy: .newlines)
        guard lines.count > 1 else { return nil }

        var points: [FlightPoint] = []

        for line in lines.dropFirst() {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            guard !trimmed.isEmpty else { continue }

            let cols = trimmed.components(separatedBy: ";")
            guard cols.count >= 7 else { continue }

            let posParts = cols[3].components(separatedBy: ",")
            guard posParts.count >= 2 else { continue }

            guard let ts  = Int(cols[0].trimmingCharacters(in: .whitespaces)),
                  let lat = Double(posParts[0].trimmingCharacters(in: .whitespaces)),
                  let lon = Double(posParts[1].trimmingCharacters(in: .whitespaces)),
                  let alt = Double(cols[4].trimmingCharacters(in: .whitespaces)),
                  let spd = Double(cols[5].trimmingCharacters(in: .whitespaces)),
                  let dir = Double(cols[6].trimmingCharacters(in: .whitespaces))
            else { continue }

            points.append(FlightPoint(
                timestamp: ts,
                coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lon),
                altitude: alt,
                speed: spd,
                heading: dir,
                utc: cols[1].trimmingCharacters(in: .whitespaces),
                callsign: cols[2].trimmingCharacters(in: .whitespaces)
            ))
        }

        return points.isEmpty ? nil : points
    }
}
