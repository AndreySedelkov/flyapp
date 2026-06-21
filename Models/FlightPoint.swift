import CoreLocation

struct FlightPoint {
    let timestamp: Int
    let coordinate: CLLocationCoordinate2D
    let altitude: Double   // feet
    let speed: Double      // knots
    let heading: Double    // degrees
    let utc: String
    let callsign: String

    var altitudeMeters: Double { altitude * 0.3048 }
    var speedKmh: Double { speed * 1.852 }
}
