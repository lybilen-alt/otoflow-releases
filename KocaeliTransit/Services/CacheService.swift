//
//  CacheService.swift
//  KocaeliTransit
//
//  Çözümlenmiş hat verisini diskte önbelleğe alan basit ve dayanıklı
//  önbellek servisi. Çevrimdışı kullanımı ve gereksiz ağ isteklerinin
//  önlenmesini sağlar.
//

import Foundation

/// Önbellek işlemlerini soyutlayan protokol (test edilebilirlik için).
protocol CacheServiceProtocol: Sendable {
    func loadLines() -> CachedPayload<[BusLine]>?
    func saveLines(_ lines: [BusLine])
    func clear()
}

/// Önbelleğe alınmış veriyi, saklandığı zamanla birlikte tutan sarmalayıcı.
struct CachedPayload<Value: Codable & Sendable>: Codable, Sendable {
    let value: Value
    let storedAt: Date

    /// Önbelleğin verilen süreye göre bayatlayıp bayatlamadığını döndürür.
    func isStale(maxAge: TimeInterval, now: Date = .now) -> Bool {
        now.timeIntervalSince(storedAt) > maxAge
    }
}

/// Uygulamanın "Caches" dizinini kullanan dosya tabanlı önbellek.
///
/// Yalnızca `Sendable` değer tipleri (URL, String) sakladığı için güvenle
/// çoklu görev arasında paylaşılabilir. Dosya işlemleri `FileManager.default`
/// (iş parçacığı güvenli) üzerinden yürütülür.
final class CacheService: CacheServiceProtocol {

    private let directoryURL: URL
    private let linesFileName = "lines.cache.json"

    init(fileManager: FileManager = .default) {
        let caches = fileManager.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        self.directoryURL = caches.appendingPathComponent("TransitCache", isDirectory: true)
        try? fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
    }

    private var linesFileURL: URL {
        directoryURL.appendingPathComponent(linesFileName)
    }

    func loadLines() -> CachedPayload<[BusLine]>? {
        guard let data = try? Data(contentsOf: linesFileURL) else { return nil }
        return try? JSONDecoder().decode(CachedPayload<[BusLine]>.self, from: data)
    }

    func saveLines(_ lines: [BusLine]) {
        let payload = CachedPayload(value: lines, storedAt: .now)
        guard let data = try? JSONEncoder().encode(payload) else { return }
        try? data.write(to: linesFileURL, options: .atomic)
    }

    func clear() {
        try? FileManager.default.removeItem(at: linesFileURL)
    }
}
