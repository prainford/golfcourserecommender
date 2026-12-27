import CoreLocation
import CourseCore

/// Asks for permission if needed, then returns one location fix.
@MainActor
final class LocationFetcher: NSObject, CLLocationManagerDelegate {
    enum LocationError: LocalizedError {
        case denied

        var errorDescription: String? {
            "Location access is off. You can turn it on in Settings."
        }
    }

    private let manager = CLLocationManager()
    private var continuation: CheckedContinuation<Coordinate, any Error>?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    /// Call this once at a time; `CourseListModel` guards against overlapping calls.
    func currentLocation() async throws -> Coordinate {
        try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            proceed()
        }
    }

    private func proceed() {
        guard continuation != nil else { return }
        switch manager.authorizationStatus {
        case .notDetermined: manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways: manager.requestLocation()
        default: finish(.failure(LocationError.denied))
        }
    }

    private func finish(_ result: Result<Coordinate, any Error>) {
        continuation?.resume(with: result)
        continuation = nil
    }

    // Core Location calls these on the main thread, where the manager was created.

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        MainActor.assumeIsolated { proceed() }
    }

    nonisolated func locationManager(
        _ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]
    ) {
        guard let point = locations.last?.coordinate else { return }
        let coordinate = Coordinate(latitude: point.latitude, longitude: point.longitude)
        MainActor.assumeIsolated { finish(.success(coordinate)) }
    }

    nonisolated func locationManager(
        _ manager: CLLocationManager, didFailWithError error: any Error
    ) {
        MainActor.assumeIsolated { finish(.failure(error)) }
    }
}
