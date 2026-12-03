import Foundation

public struct CurrentLocation: Equatable, Sendable {
    public let latitude: Double
    public let longitude: Double

    public init(latitude: Double, longitude: Double) {
        self.latitude = latitude
        self.longitude = longitude
    }
}

public enum CurrentLocationError: Error, Equatable, Sendable {
    case permissionDenied
    case restricted
    case servicesDisabled
    case unavailable
    case requestInProgress
}

public protocol CurrentLocationProviding: AnyObject {
    /// Delivers one location or error on the main thread. Retain the provider until completion.
    func requestLocation(completion: @escaping (Result<CurrentLocation, CurrentLocationError>) -> Void)
}

#if canImport(CoreLocation)
import CoreLocation

@available(macOS 11.0, *)
public final class CurrentLocationProvider: NSObject, CurrentLocationProviding, CLLocationManagerDelegate {
    private enum Phase { case idle, awaitingAuthorization, locating, checkingServices }

    private let makeManager: () -> CLLocationManager
    private let locationServicesEnabled: () -> Bool
    private var completion: ((Result<CurrentLocation, CurrentLocationError>) -> Void)?
    private var phase = Phase.idle
    private lazy var manager: CLLocationManager = {
        let manager = makeManager()
        manager.delegate = self
        return manager
    }()

    public override convenience init() {
        self.init(makeManager: CLLocationManager.init, locationServicesEnabled: CLLocationManager.locationServicesEnabled)
    }

    init(makeManager: @escaping () -> CLLocationManager, locationServicesEnabled: @escaping () -> Bool) {
        self.makeManager = makeManager
        self.locationServicesEnabled = locationServicesEnabled
    }

    /// Requests foreground location. Configure `NSLocationWhenInUseUsageDescription` in the host app.
    public func requestLocation(completion: @escaping (Result<CurrentLocation, CurrentLocationError>) -> Void) {
        DispatchQueue.runOnMainThread { [self] in
            guard phase == .idle else {
                completion(.failure(.requestInProgress))
                return
            }
            self.completion = completion
            handleAuthorization(manager.authorizationStatus)
        }
    }

    public func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        guard phase == .awaitingAuthorization, status != .notDetermined else { return }
        handleAuthorization(status)
    }

    public func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard phase == .locating else { return }
        guard let location = locations.last,
              location.horizontalAccuracy >= 0,
              CLLocationCoordinate2DIsValid(location.coordinate) else {
            finish(.failure(.unavailable))
            return
        }
        let coordinate = location.coordinate
        finish(.success(.init(latitude: coordinate.latitude, longitude: coordinate.longitude)))
    }

    public func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        guard phase == .locating else { return }
        let status = manager.authorizationStatus
        if status == .restricted {
            finish(.failure(.restricted))
        } else if status == .denied || (error as? CLError)?.code == .denied {
            finishDenied()
        } else {
            finish(.failure(.unavailable))
        }
    }

    private func handleAuthorization(_ status: CLAuthorizationStatus) {
        switch status {
        case .notDetermined:
            phase = .awaitingAuthorization
            manager.requestWhenInUseAuthorization()
        case .authorizedAlways, .authorizedWhenInUse:
            phase = .locating
            manager.requestLocation()
        case .denied:
            finishDenied()
        case .restricted:
            finish(.failure(.restricted))
        @unknown default:
            finish(.failure(.unavailable))
        }
    }

    private func finishDenied() {
        phase = .checkingServices
        DispatchQueue.global(qos: .userInitiated).async { [weak self, locationServicesEnabled] in
            let error: CurrentLocationError = locationServicesEnabled() ? .permissionDenied : .servicesDisabled
            DispatchQueue.main.async { [weak self] in self?.finish(.failure(error)) }
        }
    }

    private func finish(_ result: Result<CurrentLocation, CurrentLocationError>) {
        let completion = self.completion
        self.completion = nil
        phase = .idle
        completion?(result)
    }
}
#endif
