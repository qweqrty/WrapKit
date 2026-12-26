#if canImport(CoreLocation)
import CoreLocation
import XCTest
#if WRAPKIT_ESSENTIALS_TESTS
@testable import WrapKitPlatformFeatures
#else
@testable import WrapKit
#endif

@available(macOS 11.0, *)
final class CurrentLocationProviderTests: XCTestCase {
    private let coordinates = CurrentLocation(latitude: 42.87, longitude: 74.60)

    func test_authorizedRequestDeliversLatestLocationOnceOnMainThread() {
        let (sut, manager) = makeSUT(status: .authorizedWhenInUse)
        var results: [Result<CurrentLocation, CurrentLocationError>] = []

        sut.requestLocation {
            XCTAssertTrue(Thread.isMainThread)
            results.append($0)
        }
        XCTAssertEqual(manager.authorizationRequestCount, 0)
        XCTAssertEqual(manager.locationRequestCount, 1)
        XCTAssertTrue(results.isEmpty)

        let earlierLocation = CLLocation(latitude: 42, longitude: 74)
        sut.locationManager(manager, didUpdateLocations: [earlierLocation, makeLocation()])
        sut.locationManager(manager, didUpdateLocations: [earlierLocation])

        XCTAssertEqual(results, [.success(coordinates)])
    }

    func test_requestWaitsForPermissionBeforeGettingLocation() {
        let (sut, manager) = makeSUT(status: .notDetermined)
        var results: [Result<CurrentLocation, CurrentLocationError>] = []

        sut.requestLocation { results.append($0) }
        sut.locationManagerDidChangeAuthorization(manager)
        sut.locationManager(manager, didUpdateLocations: [makeLocation()])

        XCTAssertEqual(manager.authorizationRequestCount, 1)
        XCTAssertEqual(manager.locationRequestCount, 0)
        XCTAssertTrue(results.isEmpty)

        manager.status = .authorizedWhenInUse
        sut.locationManagerDidChangeAuthorization(manager)
        sut.locationManagerDidChangeAuthorization(manager)

        XCTAssertEqual(manager.locationRequestCount, 1)
        sut.locationManager(manager, didUpdateLocations: [makeLocation()])
        XCTAssertEqual(results, [.success(coordinates)])
    }

    func test_deniedPermissionChecksDeviceServicesOffMainThread() {
        let (sut, manager) = makeSUT(status: .notDetermined, locationServicesEnabled: {
            XCTAssertFalse(Thread.isMainThread)
            return true
        })
        let completed = expectation(description: "Permission denied")

        sut.requestLocation {
            XCTAssertTrue(Thread.isMainThread)
            XCTAssertEqual($0, .failure(.permissionDenied))
            completed.fulfill()
        }
        manager.status = .denied
        sut.locationManagerDidChangeAuthorization(manager)

        wait(for: [completed], timeout: 2)
        XCTAssertEqual(manager.locationRequestCount, 0)
    }

    func test_globallyDisabledServicesAreDistinguishedFromDeniedPermission() {
        let (sut, manager) = makeSUT(status: .denied, locationServicesEnabled: { false })
        let completed = expectation(description: "Location services disabled")

        sut.requestLocation {
            XCTAssertEqual($0, .failure(.servicesDisabled))
            completed.fulfill()
        }

        wait(for: [completed], timeout: 2)
        XCTAssertEqual(manager.authorizationRequestCount, 0)
        XCTAssertEqual(manager.locationRequestCount, 0)
    }

    func test_restrictedLocationCompletesWithoutPrompting() {
        let (sut, manager) = makeSUT(status: .restricted)
        var results: [Result<CurrentLocation, CurrentLocationError>] = []

        sut.requestLocation { results.append($0) }

        XCTAssertEqual(results, [.failure(.restricted)])
        XCTAssertEqual(manager.authorizationRequestCount, 0)
        XCTAssertEqual(manager.locationRequestCount, 0)
    }

    func test_overlappingRequestPreservesFirstCompletionAndAllowsRetryAfterFailure() {
        let (sut, manager) = makeSUT(status: .authorizedAlways)
        var first: [Result<CurrentLocation, CurrentLocationError>] = []
        var overlapping: [Result<CurrentLocation, CurrentLocationError>] = []
        var retry: [Result<CurrentLocation, CurrentLocationError>] = []

        sut.requestLocation { first.append($0) }
        sut.requestLocation { overlapping.append($0) }
        XCTAssertEqual(overlapping, [.failure(.requestInProgress)])
        XCTAssertEqual(manager.locationRequestCount, 1)

        sut.locationManager(manager, didFailWithError: CLError(.locationUnknown))
        XCTAssertEqual(first, [.failure(.unavailable)])

        sut.requestLocation { retry.append($0) }
        sut.locationManager(manager, didUpdateLocations: [makeLocation()])
        XCTAssertEqual(manager.locationRequestCount, 2)
        XCTAssertEqual(retry, [.success(coordinates)])
    }

    private func makeSUT(
        status: CLAuthorizationStatus,
        locationServicesEnabled: @escaping () -> Bool = { true }
    ) -> (CurrentLocationProvider, LocationManagerSpy) {
        let manager = LocationManagerSpy()
        manager.status = status
        return (CurrentLocationProvider(makeManager: { manager }, locationServicesEnabled: locationServicesEnabled), manager)
    }

    private func makeLocation() -> CLLocation {
        CLLocation(
            coordinate: CLLocationCoordinate2D(latitude: coordinates.latitude, longitude: coordinates.longitude),
            altitude: 0,
            horizontalAccuracy: 5,
            verticalAccuracy: 5,
            timestamp: Date()
        )
    }

    private final class LocationManagerSpy: CLLocationManager {
        var status: CLAuthorizationStatus = .notDetermined
        private(set) var authorizationRequestCount = 0
        private(set) var locationRequestCount = 0

        override var authorizationStatus: CLAuthorizationStatus { status }

        override func requestWhenInUseAuthorization() {
            authorizationRequestCount += 1
        }

        override func requestLocation() {
            locationRequestCount += 1
        }
    }
}
#endif
