//
//  NetworkError.swift
//  KocaeliTransit
//
//  Ağ katmanında oluşabilecek hataları kullanıcı dostu mesajlara eşleyen
//  merkezi hata tipi.
//

import Foundation

/// Ağ işlemleri sırasında oluşabilecek hatalar.
///
/// Her hata, kullanıcıya gösterilebilecek Türkçe bir açıklama ve işlemin
/// yeniden denenmesinin anlamlı olup olmadığını belirten `isRetryable`
/// bilgisini taşır.
enum NetworkError: LocalizedError, Equatable {

    /// Cihazın internet bağlantısı yok.
    case notConnected

    /// İstek zaman aşımına uğradı.
    case timedOut

    /// Sunucu 4xx/5xx döndürdü.
    case serverError(statusCode: Int)

    /// Gelen veri beklenen biçimde çözümlenemedi.
    case decodingFailed

    /// Geçersiz URL oluşturuldu.
    case invalidURL

    /// Sınıflandırılamayan diğer hatalar.
    case unknown

    var errorDescription: String? {
        switch self {
        case .notConnected:
            "İnternet bağlantısı bulunamadı. Lütfen bağlantınızı kontrol edip tekrar deneyin."
        case .timedOut:
            "İstek zaman aşımına uğradı. Sunucuya ulaşılamıyor olabilir."
        case .serverError(let statusCode):
            "Sunucu şu anda yanıt veremiyor (Hata \(statusCode)). Lütfen daha sonra tekrar deneyin."
        case .decodingFailed:
            "Gelen veriler işlenemedi. Uygulamanın güncel olduğundan emin olun."
        case .invalidURL:
            "Geçersiz bir adres oluşturuldu."
        case .unknown:
            "Beklenmeyen bir hata oluştu. Lütfen tekrar deneyin."
        }
    }

    /// Kullanıcıya "Yeniden Dene" düğmesi sunmanın anlamlı olup olmadığı.
    var isRetryable: Bool {
        switch self {
        case .notConnected, .timedOut, .serverError, .unknown:
            true
        case .decodingFailed, .invalidURL:
            false
        }
    }

    /// Hata durumunda gösterilecek SF Symbol adı.
    var systemImageName: String {
        switch self {
        case .notConnected: "wifi.slash"
        case .timedOut: "clock.badge.exclamationmark"
        case .serverError: "exclamationmark.icloud"
        case .decodingFailed: "doc.badge.gearshape"
        case .invalidURL: "link.badge.plus"
        case .unknown: "exclamationmark.triangle"
        }
    }

    /// Yakalanan bir `Error`'ı en uygun `NetworkError`'a dönüştürür.
    static func map(_ error: Error) -> NetworkError {
        if let networkError = error as? NetworkError {
            return networkError
        }
        if error is DecodingError {
            return .decodingFailed
        }
        let urlError = error as? URLError
        switch urlError?.code {
        case .some(.notConnectedToInternet), .some(.dataNotAllowed), .some(.networkConnectionLost):
            return .notConnected
        case .some(.timedOut):
            return .timedOut
        case .none:
            return .unknown
        default:
            return .unknown
        }
    }
}
