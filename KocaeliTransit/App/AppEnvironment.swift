//
//  AppEnvironment.swift
//  KocaeliTransit
//
//  Uygulamanın paylaşılan bağımlılıklarını (repository, ağ gözlemcisi, konum,
//  ayarlar) tek bir yerde toplayan bağımlılık kapsayıcısı. SwiftUI ortamı
//  (Environment) üzerinden tüm ekranlara dağıtılır. Bu yaklaşım, bağımlılıkların
//  tersine çevrilmesini (SOLID) ve kolay test edilebilirliği sağlar.
//

import SwiftUI
import Observation

/// Uygulama genelinde paylaşılan servisleri barındıran kapsayıcı.
@MainActor
@Observable
final class AppEnvironment {

    /// Hat verilerine erişim sağlayan depo.
    let repository: TransitRepositoryProtocol

    /// Ağ bağlantısı durumunu izleyen gözlemci.
    let networkMonitor: NetworkMonitor

    /// Kullanıcı konumunu yöneten servis.
    let locationManager: LocationManager

    /// Kullanıcı ayarları.
    let settings: AppSettings

    init(
        repository: TransitRepositoryProtocol = TransitRepository(),
        networkMonitor: NetworkMonitor = NetworkMonitor(),
        locationManager: LocationManager = LocationManager(),
        settings: AppSettings = AppSettings()
    ) {
        self.repository = repository
        self.networkMonitor = networkMonitor
        self.locationManager = locationManager
        self.settings = settings
    }
}

//
//  Not: `AppEnvironment` görünümlere nesne tabanlı ortam enjeksiyonuyla
//  aktarılır: kök görünümde `.environment(appEnvironment)`, tüketen
//  görünümlerde `@Environment(AppEnvironment.self)`. Bu yaklaşım @Observable
//  sınıflar için önerilen yöntemdir ve varsayılan bir örnek oluşturmayı
//  (dolayısıyla @MainActor izolasyon sorunlarını) gerektirmez.
//
