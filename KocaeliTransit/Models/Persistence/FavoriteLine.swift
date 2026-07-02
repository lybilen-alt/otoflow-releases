//
//  FavoriteLine.swift
//  KocaeliTransit
//
//  Kullanıcının favori hatlarını SwiftData ile kalıcı olarak saklayan model.
//

import Foundation
import SwiftData

/// Favoriye eklenmiş bir hattın kalıcı kaydı.
///
/// Yalnızca listede hızlı gösterim için gereken alanları saklar; hattın tam
/// detayları gerektiğinde depodan (repository) yeniden yüklenir.
@Model
final class FavoriteLine {

    /// Favorinin bağlı olduğu hattın kimliği. Aynı hat iki kez favoriye
    /// eklenemez.
    @Attribute(.unique) var lineID: String

    /// Gösterim için saklanan hat numarası.
    var lineNumber: String

    /// Gösterim için saklanan hat adı.
    var lineName: String

    /// Ulaşım türünün ham değeri (`TransitType.rawValue`).
    var transitTypeRaw: String

    /// Favoriye eklenme zamanı; sıralama için kullanılır.
    var addedAt: Date

    /// Kullanıcının favori listesindeki manuel sıralaması.
    var sortOrder: Int

    init(
        lineID: String,
        lineNumber: String,
        lineName: String,
        transitTypeRaw: String,
        addedAt: Date = .now,
        sortOrder: Int = 0
    ) {
        self.lineID = lineID
        self.lineNumber = lineNumber
        self.lineName = lineName
        self.transitTypeRaw = transitTypeRaw
        self.addedAt = addedAt
        self.sortOrder = sortOrder
    }

    /// Bir `BusLine`'dan favori kaydı üretir.
    convenience init(line: BusLine, sortOrder: Int = 0) {
        self.init(
            lineID: line.id,
            lineNumber: line.number,
            lineName: line.name,
            transitTypeRaw: line.type.rawValue,
            sortOrder: sortOrder
        )
    }

    /// Saklanan ham türü `TransitType` olarak çözer.
    var transitType: TransitType {
        TransitType(rawValue: transitTypeRaw) ?? .bus
    }
}
