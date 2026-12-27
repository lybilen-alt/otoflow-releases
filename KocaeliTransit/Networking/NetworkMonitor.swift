//
//  NetworkMonitor.swift
//  KocaeliTransit
//
//  Cihazın internet bağlantısı durumunu gözlemleyen gözlemlenebilir
//  (Observable) servis. Arayüz, bağlantı durumuna göre uyarı gösterir.
//

import Foundation
import Network
import Observation

/// Ağ bağlantısı durumunu canlı olarak yayınlayan gözlemci.
@MainActor
@Observable
final class NetworkMonitor {

    /// Şu anda internet bağlantısı var mı?
    private(set) var isConnected: Bool = true

    /// Aktif bağlantının türü pahalı (hücresel) mı?
    private(set) var isExpensive: Bool = false

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "tr.bel.kocaeli.NetworkMonitor")

    init() {
        start()
    }

    private func start() {
        monitor.pathUpdateHandler = { [weak self] path in
            let connected = path.status == .satisfied
            let expensive = path.isExpensive
            Task { @MainActor [weak self] in
                self?.isConnected = connected
                self?.isExpensive = expensive
            }
        }
        monitor.start(queue: queue)
    }

    /// Bağlantı izlemeyi durdurur. `NetworkMonitor` uygulama yaşam döngüsü
    /// boyunca yaşadığından genelde çağrılmaz; test/önizleme temizliği içindir.
    func stop() {
        monitor.cancel()
    }
}
