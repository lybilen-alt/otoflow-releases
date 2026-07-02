//
//  RepositoryTests.swift
//  KocaeliTransitTests
//
//  TransitRepository'nin ağ + önbellek + örnek veri geri düşüş (fallback)
//  stratejisini doğrulayan testler.
//

import Testing
import Foundation
@testable import KocaeliTransit

// MARK: - Sahte bağımlılıklar

/// Belirlenen sonucu ya da hatayı döndüren sahte ağ istemcisi.
private final class MockAPIClient: APIClientProtocol, @unchecked Sendable {
    var result: Result<[BusLine], Error>
    private(set) var callCount = 0

    init(result: Result<[BusLine], Error>) {
        self.result = result
    }

    func request<T>(_ endpoint: Endpoint, as type: T.Type) async throws -> T where T: Decodable {
        callCount += 1
        switch result {
        case .success(let lines):
            return lines as! T
        case .failure(let error):
            throw error
        }
    }
}

/// Bellek içi sahte önbellek.
private final class MockCache: CacheServiceProtocol, @unchecked Sendable {
    var stored: CachedPayload<[BusLine]>?

    func loadLines() -> CachedPayload<[BusLine]>? { stored }
    func saveLines(_ lines: [BusLine]) { stored = CachedPayload(value: lines, storedAt: .now) }
    func clear() { stored = nil }
}

@Suite("TransitRepository geri düşüş stratejisi")
struct RepositoryTests {

    private func makeLine(_ number: String) -> BusLine {
        BusLine(id: number, number: number, name: "Hat \(number)")
    }

    @Test("Başarılı ağ isteği veriyi döndürür ve önbelleğe yazar")
    func networkSuccessCachesData() async throws {
        let api = MockAPIClient(result: .success([makeLine("5"), makeLine("2")]))
        let cache = MockCache()
        let repo = TransitRepository(apiClient: api, cache: cache, maxCacheAge: 60)

        let lines = try await repo.fetchLines(forceRefresh: true)

        // Numaraya göre sıralanmış olmalı.
        #expect(lines.map(\.number) == ["2", "5"])
        // Önbelleğe yazılmış olmalı.
        #expect(cache.stored != nil)
    }

    @Test("Taze önbellek varken ağ çağrılmaz")
    func freshCacheSkipsNetwork() async throws {
        let api = MockAPIClient(result: .success([makeLine("9")]))
        let cache = MockCache()
        cache.stored = CachedPayload(value: [makeLine("1")], storedAt: .now)
        let repo = TransitRepository(apiClient: api, cache: cache, maxCacheAge: 3600)

        let lines = try await repo.fetchLines(forceRefresh: false)

        #expect(lines.map(\.number) == ["1"])
        #expect(api.callCount == 0)
    }

    @Test("Ağ hatasında bayat önbelleğe düşülür")
    func networkFailureFallsBackToCache() async throws {
        let api = MockAPIClient(result: .failure(NetworkError.timedOut))
        let cache = MockCache()
        // Bayat önbellek (uzun süre önce)
        cache.stored = CachedPayload(value: [makeLine("7")], storedAt: .distantPast)
        let repo = TransitRepository(apiClient: api, cache: cache, maxCacheAge: 60)

        let lines = try await repo.fetchLines(forceRefresh: true)

        #expect(lines.map(\.number) == ["7"])
    }

    @Test("Ağ ve önbellek yoksa örnek verilere düşülür")
    func fallsBackToSampleData() async throws {
        let api = MockAPIClient(result: .failure(NetworkError.notConnected))
        let cache = MockCache()
        let repo = TransitRepository(apiClient: api, cache: cache, maxCacheAge: 60)

        let lines = try await repo.fetchLines(forceRefresh: true)

        #expect(!lines.isEmpty)
        #expect(lines.count == SampleData.lines.count)
    }

    @Test("Kimliğe göre tek hat getirilir")
    func fetchLineByID() async throws {
        let api = MockAPIClient(result: .success([makeLine("3"), makeLine("4")]))
        let cache = MockCache()
        let repo = TransitRepository(apiClient: api, cache: cache, maxCacheAge: 60)

        let line = try await repo.fetchLine(id: "4")
        #expect(line?.number == "4")

        let missing = try await repo.fetchLine(id: "999")
        #expect(missing == nil)
    }
}
