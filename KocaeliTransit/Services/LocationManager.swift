//
//  LocationManager.swift
//  KocaeliTransit
//
//  Kullanıcı konumunu yöneten gözlemlenebilir servis. Yakın durakların
//  hesaplanması ve harita üzerinde kullanıcının konumunun gösterilmesi için
//  kullanılır. İzin akışı Apple Human Interface Guidelines'a uygundur.
//

import Foundation
import CoreLocation
import Observation

/// CoreLocation'ı SwiftUI dünyasına taşıyan gözlemlenebilir sarmalayıcı.
@MainActor
@Observable
final class LocationManager: NSObject {

    /// Kullanıcının en güncel konumu.
    private(set) var currentLocation: CLLocation?

    /// Mevcut yetkilendirme durumu.
    private(set) var authorizationStatus: CLAuthorizationStatus

    /// Konum güncellemesi sırasında oluşan hata mesajı (varsa).
    private(set) var locationError: String?

    private let manager = CLLocationManager()

    override init() {
        self.authorizationStatus = manager.authorizationStatus
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        // Pil tasarrufu: yalnızca 50 m'den fazla hareket ettikçe güncelle.
        manager.distanceFilter = 50
    }

    /// Kullanılabilirlik: kullanıcı izin verdi mi?
    var isAuthorized: Bool {
        authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways
    }

    /// Konum iznini ister. Zaten reddedildiyse ayarları açması için bilgi verir.
    func requestPermission() {
        switch authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            manager.startUpdatingLocation()
        default:
            locationError = "Konum izni verilmedi. Yakın durakları görmek için Ayarlar'dan izin verebilirsiniz."
        }
    }

    /// Tek seferlik konum güncellemesi başlatır.
    func requestLocation() {
        guard isAuthorized else {
            requestPermission()
            return
        }
        manager.requestLocation()
    }

    /// Verilen duraklar arasından kullanıcıya en yakın olanları sıralar.
    /// - Parameters:
    ///   - stops: Değerlendirilecek duraklar.
    ///   - limit: Döndürülecek azami durak sayısı.
    /// - Returns: (durak, mesafe-metre) çiftleri, en yakından başlayarak.
    func nearestStops(from stops: [Stop], limit: Int = 5) -> [(stop: Stop, distance: CLLocationDistance)] {
        guard let currentLocation else { return [] }
        return stops
            .compactMap { stop -> (Stop, CLLocationDistance)? in
                guard let coordinate = stop.coordinate else { return nil }
                let location = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
                return (stop, currentLocation.distance(from: location))
            }
            .sorted { $0.1 < $1.1 }
            .prefix(limit)
            .map { (stop: $0.0, distance: $0.1) }
    }
}

// MARK: - CLLocationManagerDelegate

extension LocationManager: CLLocationManagerDelegate {

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        // Yalnızca Sendable değeri (durum) ana aktöre taşınır; non-Sendable
        // `manager` gönderilmez, gerektiğinde `self.manager` kullanılır.
        let status = manager.authorizationStatus
        Task { @MainActor in
            self.authorizationStatus = status
            if status == .authorizedWhenInUse || status == .authorizedAlways {
                self.locationError = nil
                self.manager.requestLocation()
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        Task { @MainActor in
            self.currentLocation = location
            self.locationError = nil
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // Gerekli bilgi burada (nonisolated bağlamda) çıkarılır; `error`
        // ana aktöre taşınmaz.
        let isLocationUnknown = (error as? CLError)?.code == .locationUnknown
        Task { @MainActor in
            // "Konum bulunamadı" gibi geçici hatalar kullanıcıyı rahatsız etmesin.
            if isLocationUnknown { return }
            self.locationError = "Konum alınamadı. Lütfen daha sonra tekrar deneyin."
        }
    }
}
