//
//  APIClient.swift
//  KocaeliTransit
//
//  URLSession tabanlı, async/await kullanan genel amaçlı ağ istemcisi.
//  Tüm hata yönetimi ve JSON çözümlemesi burada merkezileşir.
//

import Foundation

/// Ağ isteklerini soyutlayan protokol. Testlerde sahte (mock) uygulama
/// enjekte edilebilmesi için kullanılır (Bağımlılığın Tersine Çevrilmesi — SOLID).
protocol APIClientProtocol: Sendable {
    /// Verilen uç noktadan `Decodable` bir değer indirir.
    func request<T: Decodable>(_ endpoint: Endpoint, as type: T.Type) async throws -> T
}

/// `URLSession` üzerine kurulu somut ağ istemcisi.
final class APIClient: APIClientProtocol {

    private let session: URLSession

    init(session: URLSession? = nil) {
        self.session = session ?? Self.makeSession()
    }

    /// Her istek için taze bir çözümleyici üretir. `JSONDecoder` `Sendable`
    /// olmadığından, örneği saklamak yerine istek başına oluşturulur.
    private func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .useDefaultKeys
        return decoder
    }

    /// Önbellek ve zaman aşımı ayarları yapılandırılmış bir `URLSession` üretir.
    private static func makeSession() -> URLSession {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 20
        configuration.timeoutIntervalForResource = 30
        configuration.requestCachePolicy = .reloadRevalidatingCacheData
        configuration.urlCache = URLCache(
            memoryCapacity: 10 * 1024 * 1024,   // 10 MB bellek
            diskCapacity: 50 * 1024 * 1024,     // 50 MB disk
            diskPath: "kocaeli_transit_url_cache"
        )
        configuration.waitsForConnectivity = false
        return URLSession(configuration: configuration)
    }

    func request<T: Decodable>(_ endpoint: Endpoint, as type: T.Type) async throws -> T {
        let request = try endpoint.makeRequest()

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw NetworkError.map(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.unknown
        }
        guard (200..<300).contains(httpResponse.statusCode) else {
            throw NetworkError.serverError(statusCode: httpResponse.statusCode)
        }

        do {
            return try makeDecoder().decode(T.self, from: data)
        } catch {
            throw NetworkError.decodingFailed
        }
    }
}
