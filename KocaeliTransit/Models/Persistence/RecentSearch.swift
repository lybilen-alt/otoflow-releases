//
//  RecentSearch.swift
//  KocaeliTransit
//
//  Kullanıcının son aramalarını SwiftData ile saklayan model.
//

import Foundation
import SwiftData

/// Kullanıcının gerçekleştirdiği tek bir arama kaydı.
@Model
final class RecentSearch {

    /// Aranan metin. Aynı terim tekrar aranırsa `searchedAt` güncellenir,
    /// yeni kayıt oluşturulmaz.
    @Attribute(.unique) var term: String

    /// Aramanın en son yapıldığı zaman; sıralama için kullanılır.
    var searchedAt: Date

    /// İsteğe bağlı: arama doğrudan bir hatta tıklanarak yapıldıysa hattın kimliği.
    var associatedLineID: String?

    init(term: String, searchedAt: Date = .now, associatedLineID: String? = nil) {
        self.term = term
        self.searchedAt = searchedAt
        self.associatedLineID = associatedLineID
    }
}
