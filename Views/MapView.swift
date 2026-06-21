import SwiftUI
import MapKit

// MARK: - Overlay wrappers (carry color + role metadata)

final class RoutePolyline: MKPolyline {
    var flightColor: UIColor = .cyan
    var isTraveled: Bool = false
}

// MARK: - Plane annotation

final class PlaneAnnotation: NSObject, MKAnnotation {
    @objc dynamic var coordinate: CLLocationCoordinate2D
    var heading: Double

    init(coordinate: CLLocationCoordinate2D = .init(), heading: Double = 0) {
        self.coordinate = coordinate
        self.heading = heading
    }
}

final class PlaneAnnotationView: MKAnnotationView {
    private let label = UILabel()

    override init(annotation: MKAnnotation?, reuseIdentifier: String?) {
        super.init(annotation: annotation, reuseIdentifier: reuseIdentifier)
        label.text = "✈"
        label.font = .systemFont(ofSize: 30)
        label.sizeToFit()
        addSubview(label)
        bounds = CGRect(x: 0, y: 0, width: 40, height: 40)
        label.center = CGPoint(x: 20, y: 20)
        centerOffset = .zero
        isUserInteractionEnabled = false
    }

    required init?(coder: NSCoder) { nil }

    func apply(heading: Double) {
        // ✈ faces right by default → subtract 90° to point north at heading=0
        let radians = CGFloat((heading - 90) * .pi / 180)
        transform = CGAffineTransform(rotationAngle: radians)
    }
}

// MARK: - UIViewRepresentable

struct MapView: UIViewRepresentable {
    @ObservedObject var vm: PlaybackViewModel

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        map.overrideUserInterfaceStyle = .dark
        map.showsUserLocation = false
        map.isRotateEnabled = false
        map.isPitchEnabled = false
        map.delegate = context.coordinator

        let plane = PlaneAnnotation()
        map.addAnnotation(plane)
        context.coordinator.planeAnnotation = plane

        return map
    }

    func updateUIView(_ mapView: MKMapView, context: Context) {
        context.coordinator.update(mapView: mapView, vm: vm)
    }

    func makeCoordinator() -> Coordinator { Coordinator() }
}

// MARK: - Coordinator

final class Coordinator: NSObject, MKMapViewDelegate {
    var planeAnnotation: PlaneAnnotation?
    private var lastIndex: Int = -1
    private var lastFlightIds: Set<UUID> = []
    private var lastVisibleIds: Set<UUID> = []
    private var didZoom = false

    func update(mapView: MKMapView, vm: PlaybackViewModel) {
        let visibleIds = Set(vm.flights.filter { $0.isVisible }.map { $0.id })

        // Rebuild all full-route overlays when visible set changes
        if visibleIds != lastVisibleIds {
            lastVisibleIds = visibleIds
            lastIndex = -1
            rebuildRoutes(mapView: mapView, vm: vm)

            if !didZoom, let flight = vm.activeFlight {
                didZoom = true
                zoom(mapView: mapView, to: flight)
            }
        }

        // Update plane + traveled when index changes
        guard vm.currentIndex != lastIndex else { return }
        lastIndex = vm.currentIndex
        updateTraveled(mapView: mapView, vm: vm)
        updatePlane(mapView: mapView, vm: vm)
    }

    // MARK: Full routes

    private func rebuildRoutes(mapView: MKMapView, vm: PlaybackViewModel) {
        mapView.removeOverlays(mapView.overlays)

        for flight in vm.flights where flight.isVisible {
            let coords = flight.points.map { $0.coordinate }
            guard coords.count >= 2 else { continue }
            let poly = RoutePolyline(coordinates: coords, count: coords.count)
            poly.flightColor = UIColor(flight.color)
            poly.isTraveled = false
            mapView.addOverlay(poly, level: .aboveRoads)
        }
    }

    // MARK: Traveled overlay

    private func updateTraveled(mapView: MKMapView, vm: PlaybackViewModel) {
        // Remove previous traveled overlays
        mapView.overlays
            .compactMap { $0 as? RoutePolyline }
            .filter { $0.isTraveled }
            .forEach { mapView.removeOverlay($0) }

        guard let flight = vm.activeFlight, vm.currentIndex > 0 else { return }

        let count = min(vm.currentIndex + 1, flight.points.count)
        guard count >= 2 else { return }
        let coords = flight.points.prefix(count).map { $0.coordinate }
        let poly = RoutePolyline(coordinates: coords, count: coords.count)
        poly.flightColor = UIColor(flight.color)
        poly.isTraveled = true
        mapView.addOverlay(poly, level: .aboveRoads)
    }

    // MARK: Plane position

    private func updatePlane(mapView: MKMapView, vm: PlaybackViewModel) {
        guard let point = vm.currentPoint,
              let plane = planeAnnotation else { return }

        plane.coordinate = point.coordinate

        if let view = mapView.view(for: plane) as? PlaneAnnotationView {
            UIView.animate(withDuration: 0.12) {
                view.apply(heading: point.heading)
            }
        }
    }

    // MARK: Initial zoom

    private func zoom(mapView: MKMapView, to flight: Flight) {
        guard !flight.points.isEmpty else { return }
        var minLat = 90.0, maxLat = -90.0, minLon = 180.0, maxLon = -180.0
        for p in flight.points {
            minLat = min(minLat, p.coordinate.latitude)
            maxLat = max(maxLat, p.coordinate.latitude)
            minLon = min(minLon, p.coordinate.longitude)
            maxLon = max(maxLon, p.coordinate.longitude)
        }
        let region = MKCoordinateRegion(
            center: CLLocationCoordinate2D(
                latitude: (minLat + maxLat) / 2,
                longitude: (minLon + maxLon) / 2
            ),
            span: MKCoordinateSpan(
                latitudeDelta: (maxLat - minLat) * 1.4,
                longitudeDelta: (maxLon - minLon) * 1.4
            )
        )
        mapView.setRegion(region, animated: true)
    }

    // MARK: MKMapViewDelegate

    func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
        guard let poly = overlay as? RoutePolyline else { return MKOverlayRenderer(overlay: overlay) }
        let r = MKPolylineRenderer(polyline: poly)
        r.strokeColor = poly.isTraveled
            ? poly.flightColor.withAlphaComponent(0.9)
            : poly.flightColor.withAlphaComponent(0.25)
        r.lineWidth = poly.isTraveled ? 3 : 2
        return r
    }

    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
        guard annotation is PlaneAnnotation else { return nil }
        return PlaneAnnotationView(annotation: annotation, reuseIdentifier: "plane")
    }
}
