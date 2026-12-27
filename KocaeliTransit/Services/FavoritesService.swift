//
//  FavoritesService.swift
//  KocaeliTransit
//
//  Favori hatların eklenmesi, kaldırılması ve düzenlenmesini SwiftData
//  üzerinden yöneten servis. Tek sorumluluğu favori kalıcılığıdır (SRP).
//

import Foundation
import SwiftData

/// Favori işlemlerini yürüten `@MainActor` servis.
@MainActor
final class FavoritesService {

    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    /// Tüm favorileri kullanıcı sıralamasına göre döndürür.
    func allFavorites() -> [FavoriteLine] {
        let descriptor = FetchDescriptor<FavoriteLine>(
            sortBy: [
                SortDescriptor(\.sortOrder, order: .forward),
                SortDescriptor(\.addedAt, order: .reverse)
            ]
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    /// Verilen hattın favoride olup olmadığını döndürür.
    func isFavorite(lineID: String) -> Bool {
        let descriptor = FetchDescriptor<FavoriteLine>(
            predicate: #Predicate { $0.lineID == lineID }
        )
        let count = (try? modelContext.fetchCount(descriptor)) ?? 0
        return count > 0
    }

    /// Favori durumunu tersine çevirir (ekle / kaldır).
    func toggle(_ line: BusLine) {
        if isFavorite(lineID: line.id) {
            remove(lineID: line.id)
        } else {
            add(line)
        }
    }

    /// Hattı favorilere ekler. Zaten favoriyse hiçbir şey yapmaz.
    func add(_ line: BusLine) {
        guard !isFavorite(lineID: line.id) else { return }
        let nextOrder = (allFavorites().map(\.sortOrder).max() ?? -1) + 1
        let favorite = FavoriteLine(line: line, sortOrder: nextOrder)
        modelContext.insert(favorite)
        save()
    }

    /// Hattı favorilerden kaldırır.
    func remove(lineID: String) {
        let descriptor = FetchDescriptor<FavoriteLine>(
            predicate: #Predicate { $0.lineID == lineID }
        )
        guard let matches = try? modelContext.fetch(descriptor) else { return }
        for match in matches {
            modelContext.delete(match)
        }
        save()
    }

    /// Kullanıcının sürükleyerek yaptığı yeni sıralamayı kalıcı hale getirir.
    func reorder(_ favorites: [FavoriteLine]) {
        for (index, favorite) in favorites.enumerated() {
            favorite.sortOrder = index
        }
        save()
    }

    private func save() {
        try? modelContext.save()
    }
}
