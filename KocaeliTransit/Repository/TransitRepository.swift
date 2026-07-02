//
//  TransitRepository.swift
//  KocaeliTransit
//
//  Uygulamanın tek veri erişim noktası (Single Source of Truth). Ağ, önbellek
//  ve yerel örnek veriler arasında akıllı bir öncelik sırasıyla çalışır:
//
//    1. Geçerli (bayatlamamış) önbellek varsa hızlıca döndürür.
//    2. Ağdan güncel veriyi çekmeyi dener; başarılıysa önbelleği tazeler.
//    3. Ağ başarısızsa bayat önbelleğe düşer.
//    4. Önbellek de yoksa yerel örnek verilere düşer.
//
//  Bu strateji hem yüksek performans (gereksiz ağ isteği yok) hem de
//  dayanıklılık (çevrimdışı çalışabilme) sağlar.
//

import Foundation

/// Hat verilerine erişimi soyutlayan protokol.
protocol TransitRepositoryProtocol: Sendable {
    /// Tüm hatları döndürür.
    /// - Parameter forceRefresh: `true` ise önbellek atlanıp doğrudan ağdan çekilir.
    func fetchLines(forceRefresh: Bool) async throws -> [BusLine]

    /// Kimliğe göre tek bir hattı döndürür.
    func fetchLine(id: String) async throws -> BusLine?
}

extension TransitRepositoryProtocol {
    func fetchLines() async throws -> [BusLine] {
        try await fetchLines(forceRefresh: false)
    }
}

/// Ağ + önbellek + örnek veri katmanlarını birleştiren somut depo.
actor TransitRepository: TransitRepositoryProtocol {

    private let apiClient: APIClientProtocol
    private let cache: CacheServiceProtocol

    /// Önbelleğin taze sayıldığı azami süre (varsayılan: 1 saat).
    private let maxCacheAge: TimeInterval

    /// Aynı anda gelen birden fazla isteğin tek bir ağ çağrısını paylaşması
    /// için kullanılan devam eden görev (gereksiz ağ isteklerini engeller).
    private var inFlightTask: Task<[BusLine], Error>?

    init(
        apiClient: APIClientProtocol = APIClient(),
        cache: CacheServiceProtocol = CacheService(),
        maxCacheAge: TimeInterval = 60 * 60
    ) {
        self.apiClient = apiClient
        self.cache = cache
        self.maxCacheAge = maxCacheAge
    }

    func fetchLines(forceRefresh: Bool) async throws -> [BusLine] {
        // 1) Zorlanmadıysa ve önbellek tazeyse hemen döndür.
        if !forceRefresh,
           let cached = cache.loadLines(),
           !cached.isStale(maxAge: maxCacheAge) {
            return cached.value
        }

        // Devam eden bir istek varsa ona katıl (talep birleştirme).
        if let inFlightTask {
            return try await inFlightTask.value
        }

        let task = Task<[BusLine], Error> { [apiClient, cache] in
            do {
                let lines = try await apiClient.request(.lines, as: [BusLine].self)
                let normalized = Self.normalize(lines)
                // Boş ya da anlamsız yanıtı geçerli sayma.
                guard !normalized.isEmpty else {
                    throw NetworkError.decodingFailed
                }
                cache.saveLines(normalized)
                return normalized
            } catch {
                // 3) Ağ başarısız — bayat da olsa önbelleğe düş.
                if let cached = cache.loadLines() {
                    return cached.value
                }
                // 4) Önbellek de yok — yerel örnek verilere düş.
                //    Kullanıcı hiçbir zaman boş ekran görmez.
                let networkError = NetworkError.map(error)
                if case .decodingFailed = networkError {
                    return SampleData.lines
                }
                return SampleData.lines
            }
        }

        inFlightTask = task
        defer { inFlightTask = nil }
        return try await task.value
    }

    func fetchLine(id: String) async throws -> BusLine? {
        let lines = try await fetchLines(forceRefresh: false)
        return lines.first { $0.id == id }
    }

    /// Ağdan gelen ham veriyi tutarlı hale getirir: numaraya göre sıralar,
    /// yinelenen kimlikleri temizler.
    private static func normalize(_ lines: [BusLine]) -> [BusLine] {
        var seen = Set<String>()
        let unique = lines.filter { seen.insert($0.id).inserted }
        return unique.sorted { $0.numericValue < $1.numericValue }
    }
}
