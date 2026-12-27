//
//  RecentSearchService.swift
//  KocaeliTransit
//
//  Son aramaların kaydedilmesi ve yönetilmesini SwiftData üzerinden yapan
//  servis. En fazla belirli sayıda kayıt tutar (LRU davranışı).
//

import Foundation
import SwiftData

/// Son arama geçmişini yöneten `@MainActor` servis.
@MainActor
final class RecentSearchService {

    private let modelContext: ModelContext
    private let maxItems: Int

    init(modelContext: ModelContext, maxItems: Int = 10) {
        self.modelContext = modelContext
        self.maxItems = maxItems
    }

    /// Son aramaları en yeniden eskiye doğru döndürür.
    func recentSearches() -> [RecentSearch] {
        let descriptor = FetchDescriptor<RecentSearch>(
            sortBy: [SortDescriptor(\.searchedAt, order: .reverse)]
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    /// Bir arama terimini kaydeder. Terim zaten varsa zamanını günceller;
    /// sınır aşılırsa en eski kayıt silinir.
    func record(term: String, lineID: String? = nil) {
        let trimmed = term.trimmingCharacters(in: .whitespacesAndNewlines)
        // Tek haneli hat numaraları da (örn. "1", "5") kaydedilebilmeli.
        guard !trimmed.isEmpty else { return }

        let descriptor = FetchDescriptor<RecentSearch>(
            predicate: #Predicate { $0.term == trimmed }
        )
        if let existing = try? modelContext.fetch(descriptor).first {
            existing.searchedAt = .now
            if let lineID { existing.associatedLineID = lineID }
        } else {
            modelContext.insert(RecentSearch(term: trimmed, associatedLineID: lineID))
        }
        save()
        enforceLimit()
    }

    /// Tek bir arama kaydını siler.
    func delete(_ search: RecentSearch) {
        modelContext.delete(search)
        save()
    }

    /// Tüm arama geçmişini temizler.
    func clearAll() {
        for search in recentSearches() {
            modelContext.delete(search)
        }
        save()
    }

    /// Kayıt sayısını üst sınırda tutar.
    private func enforceLimit() {
        let all = recentSearches()
        guard all.count > maxItems else { return }
        for search in all[maxItems...] {
            modelContext.delete(search)
        }
        save()
    }

    private func save() {
        try? modelContext.save()
    }
}
