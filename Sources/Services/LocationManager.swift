import Foundation
import CoreLocation
import UIKit

@MainActor
final class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published private(set) var location: CLLocation?
    @Published private(set) var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published private(set) var locationName = ""
    private let manager = CLLocationManager()
    private let geocoder = CLGeocoder()
    private let shared = UserDefaults(suiteName: "group.com.khouryg.fryday")
    private var lastGeocoded: CLLocation?
    private var geocodingLocation: CLLocation?
    private var geocodeGeneration = UUID()
    private var geocodeRetryAfter = Date.distantPast
    private var wantsUpdates = false
    private var isUpdating = false

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
        manager.distanceFilter = 1000
        authorizationStatus = manager.authorizationStatus
    }

    func requestPermission() {
        wantsUpdates = true
        authorizationStatus = manager.authorizationStatus
        switch authorizationStatus {
        case .notDetermined: manager.requestWhenInUseAuthorization()
        case .authorizedAlways, .authorizedWhenInUse: startIfNeeded()
        default: break
        }
    }

    private func startIfNeeded() {
        guard wantsUpdates, !isUpdating else { return }
        isUpdating = true
        manager.startUpdatingLocation()
    }

    func stopUpdatingLocation() {
        wantsUpdates = false
        isUpdating = false
        manager.stopUpdatingLocation()
        geocodeGeneration = UUID()
        geocodingLocation = nil
        geocoder.cancelGeocode()
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor [weak self] in
            self?.handleAuthorizationChange(status)
        }
    }

    private func handleAuthorizationChange(_ status: CLAuthorizationStatus) {
        authorizationStatus = status
        if status == .authorizedAlways || status == .authorizedWhenInUse {
            startIfNeeded()
        } else {
            isUpdating = false
            manager.stopUpdatingLocation()
            location = nil
            locationName = ""
            shared?.removeObject(forKey: "locationName")
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        Task { @MainActor [weak self] in
            self?.handleLocations(locations)
        }
    }

    private func handleLocations(_ locations: [CLLocation]) {
        guard wantsUpdates,
              let value = locations.last(where: { $0.horizontalAccuracy >= 0 && abs($0.timestamp.timeIntervalSinceNow) < 300 }) else { return }
        location = value
        if lastGeocoded.map({ $0.distance(from: value) < 1000 }) == true { return }
        guard Date() >= geocodeRetryAfter else { return }
        if geocodingLocation.map({ $0.distance(from: value) < 1000 }) == true { return }
        geocoder.cancelGeocode()
        geocodingLocation = value
        let generation = UUID()
        geocodeGeneration = generation
        geocoder.reverseGeocodeLocation(value) { [weak self] places, error in
            Task { @MainActor in
                guard let self, self.wantsUpdates, self.geocodeGeneration == generation else { return }
                self.geocodingLocation = nil
                guard error == nil else {
                    self.geocodeRetryAfter = Date().addingTimeInterval(60)
                    return
                }
                self.lastGeocoded = value
                let place = places?.first
                self.locationName = place?.locality
                    ?? place?.subLocality
                    ?? place?.subAdministrativeArea
                    ?? place?.administrativeArea
                    ?? place?.areasOfInterest?.first
                    ?? place?.ocean
                    ?? place?.name
                    ?? ""
                self.shared?.set(self.locationName, forKey: "locationName")
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) { }

    func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
    }
}
