//
//  Endpoint.swift
//  KocaeliTransit
//
//  Ağ isteklerini tip güvenli biçimde tanımlayan yapı. URLSession ile
//  kullanılacak `URLRequest`'leri üretir.
//

import Foundation

/// Tek bir uç noktayı (endpoint) tanımlar.
struct Endpoint {

    /// Kocaeli Büyükşehir Belediyesi toplu taşıma verilerinin temel adresi.
    ///
    /// Not: Resmi açık bir REST API'si bulunmadığında, uygulama bu adresten
    /// veri çekmeyi dener ve başarısız olursa yerel örnek/önbellek verisine
    /// düşer. Adres, ileride resmi API yayımlandığında tek noktadan güncellenir.
    static let baseURL = URL(string: "https://www.kocaeli.bel.tr")!

    let path: String
    let queryItems: [URLQueryItem]
    let method: HTTPMethod

    init(path: String, queryItems: [URLQueryItem] = [], method: HTTPMethod = .get) {
        self.path = path
        self.queryItems = queryItems
        self.method = method
    }

    /// Uç noktadan bir `URLRequest` üretir.
    func makeRequest(baseURL: URL = Endpoint.baseURL) throws -> URLRequest {
        guard var components = URLComponents(
            url: baseURL.appendingPathComponent(path),
            resolvingAgainstBaseURL: false
        ) else {
            throw NetworkError.invalidURL
        }
        if !queryItems.isEmpty {
            components.queryItems = queryItems
        }
        guard let url = components.url else { throw NetworkError.invalidURL }

        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 20
        return request
    }
}

/// Desteklenen HTTP metotları.
enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
}

// MARK: - Uygulamaya özel uç noktalar

extension Endpoint {
    /// Tüm hatların listesi.
    static let lines = Endpoint(path: "/api/hatlar")

    /// Belirli bir hattın detayı.
    static func lineDetail(id: String) -> Endpoint {
        Endpoint(path: "/api/hatlar/\(id)")
    }
}
