import SwiftUI
import Combine

class PlaybackViewModel: ObservableObject {

    // MARK: - Published state

    @Published var flights: [Flight] = []
    @Published var isPlaying: Bool = false
    @Published var currentIndex: Int = 0

    @Published var speed: Double = 1.0 {
        didSet { lastWallTime = Date().timeIntervalSinceReferenceDate }
    }

    // MARK: - Speed options (for Dynamic Island prep: keep as value+label pairs)

    let speedOptions: [(label: String, value: Double)] = [
        ("1×", 1), ("10×", 10), ("60×", 60), ("180×", 180), ("600×", 600)
    ]

    // MARK: - Internals

    private var timer: Timer?
    private var lastWallTime: TimeInterval = 0
    private var flightTimeElapsed: Double = 0

    // MARK: - Computed

    var activeFlight: Flight? { flights.first(where: { $0.isVisible }) }

    var currentPoint: FlightPoint? { activeFlight?.points[safe: currentIndex] }

    var progress: Double {
        guard let count = activeFlight?.points.count, count > 1 else { return 0 }
        return Double(currentIndex) / Double(count - 1)
    }

    // MARK: - Init

    init() {
        loadEmbeddedFlight()
        restorePosition()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { self.play() }
    }

    // MARK: - Playback control

    func play() {
        guard !isPlaying, let flight = activeFlight else { return }
        if currentIndex >= flight.points.count - 1 {
            currentIndex = 0
            flightTimeElapsed = Double(flight.points.first?.timestamp ?? 0)
        } else if let p = flight.points[safe: currentIndex] {
            flightTimeElapsed = Double(p.timestamp)
        }
        isPlaying = true
        lastWallTime = Date().timeIntervalSinceReferenceDate
        let t = Timer(timeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in self?.tick() }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    func pause() {
        isPlaying = false
        timer?.invalidate()
        timer = nil
        savePosition()
    }

    func togglePlayPause() { isPlaying ? pause() : play() }

    func reset() {
        pause()
        currentIndex = 0
        flightTimeElapsed = Double(activeFlight?.points.first?.timestamp ?? 0)
    }

    func seek(to fraction: Double) {
        guard let flight = activeFlight else { return }
        let idx = Int((fraction * Double(flight.points.count - 1)).rounded())
        currentIndex = max(0, min(idx, flight.points.count - 1))
        if let p = flight.points[safe: currentIndex] {
            flightTimeElapsed = Double(p.timestamp)
        }
        savePosition()
    }

    // MARK: - Timer tick

    private func tick() {
        guard let flight = activeFlight, !flight.points.isEmpty else { return }

        let now = Date().timeIntervalSinceReferenceDate
        let wall = now - lastWallTime
        lastWallTime = now
        flightTimeElapsed += wall * speed

        var newIndex = currentIndex
        while newIndex < flight.points.count - 1,
              Double(flight.points[newIndex + 1].timestamp) <= flightTimeElapsed {
            newIndex += 1
        }

        if newIndex != currentIndex { currentIndex = newIndex }

        if newIndex >= flight.points.count - 1 { pause() }
    }

    // MARK: - Data loading

    func loadEmbeddedFlight() {
        guard let url = Bundle.main.url(forResource: "MFX5539", withExtension: "csv"),
              let content = try? String(contentsOf: url, encoding: .utf8),
              let points = CSVParser.parse(content: content) else { return }

        let flight = Flight(
            id: UUID(),
            callsign: points.first?.callsign ?? "MFX5539",
            points: points,
            isVisible: true,
            color: Flight.palette[0]
        )
        flights = [flight]
        flightTimeElapsed = Double(points.first?.timestamp ?? 0)
    }

    func loadCSV(content: String) {
        guard let points = CSVParser.parse(content: content) else { return }
        let colorIdx = flights.count % Flight.palette.count
        flights.append(Flight(
            id: UUID(),
            callsign: points.first?.callsign ?? "Unknown",
            points: points,
            isVisible: true,
            color: Flight.palette[colorIdx]
        ))
    }

    func toggleVisibility(of flight: Flight) {
        guard let i = flights.firstIndex(where: { $0.id == flight.id }) else { return }
        flights[i].isVisible.toggle()
    }

    func removeFlight(_ flight: Flight) {
        flights.removeAll { $0.id == flight.id }
    }

    // MARK: - Persistence

    private let kIndex = "ft_index"
    private let kSpeed = "ft_speed"

    func savePosition() {
        UserDefaults.standard.set(currentIndex, forKey: kIndex)
        UserDefaults.standard.set(speed, forKey: kSpeed)
    }

    private func restorePosition() {
        let s = UserDefaults.standard.double(forKey: kSpeed)
        if s > 0 { speed = s }

        let idx = UserDefaults.standard.integer(forKey: kIndex)
        if let count = activeFlight?.points.count, idx < count {
            currentIndex = idx
            flightTimeElapsed = Double(activeFlight?.points[idx].timestamp ?? 0)
        }
    }

    // MARK: - Dynamic Island hook (add Live Activity update here in next iteration)
    // func startLiveActivity() { ... }
    // func updateLiveActivity() { ... }
}
