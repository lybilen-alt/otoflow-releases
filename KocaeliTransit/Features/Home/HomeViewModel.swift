//
//  HomeViewModel.swift
//  KocaeliTransit
//
//  Ana sayfanın iş mantığını yöneten görünüm modeli (MVVM). Hatların
//  yüklenmesi, aranması, filtrelenmesi ve sıralanmasından sorumludur.
//

import Foundation
import Observation

/// Bir ekranın genel yükleme durumunu temsil eden yeniden kullanılabilir tip.
enum LoadState<Value>: Equatable where Value: Equatable {
    case idle
    case loading
    case loaded(Value)
    case failed(NetworkError)

    static func == (lhs: LoadState<Value>, rhs: LoadState<Value>) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle), (.loading, .loading): true
        case let (.loaded(a), .loaded(b)): a == b
        case let (.failed(a), .failed(b)): a == b
        default: false
        }
    }
}

/// Hatların sıralama biçimi.
enum LineSortOrder: String, CaseIterable, Identifiable {
    case numberAscending
    case numberDescending
    case nameAscending

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .numberAscending: "Numara (Artan)"
        case .numberDescending: "Numara (Azalan)"
        case .nameAscending: "İsme Göre"
        }
    }
}

@MainActor
@Observable
final class HomeViewModel {

    private let repository: TransitRepositoryProtocol

    /// Ham veri yükleme durumu.
    private(set) var state: LoadState<[BusLine]> = .idle

    /// Kullanıcının arama metni.
    var searchText: String = ""

    /// Seçili ulaşım türü filtresi (`nil` = tümü).
    var selectedType: TransitType?

    /// Seçili sıralama biçimi.
    var sortOrder: LineSortOrder = .numberAscending

    init(repository: TransitRepositoryProtocol) {
        self.repository = repository
    }

    /// Kaynak veriler (filtrelenmemiş).
    private var allLines: [BusLine] {
        if case let .loaded(lines) = state { return lines }
        return []
    }

    /// Arama, filtre ve sıralama uygulanmış nihai liste.
    var displayedLines: [BusLine] {
        var lines = allLines

        if let selectedType {
            lines = lines.filter { $0.type == selectedType }
        }

        let term = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !term.isEmpty {
            lines = lines.filter { $0.matches(searchTerm: term) }
        }

        return sort(lines)
    }

    /// Filtreleme çubuğunda gösterilecek, veride mevcut olan türler.
    var availableTypes: [TransitType] {
        let present = Set(allLines.map(\.type))
        return TransitType.allCases.filter { present.contains($0) }
    }

    /// Herhangi bir filtre veya arama etkin mi?
    var isFiltering: Bool {
        selectedType != nil || !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func sort(_ lines: [BusLine]) -> [BusLine] {
        switch sortOrder {
        case .numberAscending:
            lines.sorted { $0.numericValue < $1.numericValue }
        case .numberDescending:
            lines.sorted { $0.numericValue > $1.numericValue }
        case .nameAscending:
            lines.sorted { $0.name.normalizedForSearch() < $1.name.normalizedForSearch() }
        }
    }

    /// Hatları yükler. `forceRefresh` ile önbellek atlanabilir.
    func loadLines(forceRefresh: Bool = false) async {
        if case .loaded = state, !forceRefresh { return }
        if !forceRefresh { state = .loading }
        do {
            let lines = try await repository.fetchLines(forceRefresh: forceRefresh)
            state = .loaded(lines)
        } catch {
            state = .failed(NetworkError.map(error))
        }
    }

    /// Kullanıcı "yenile" hareketini (pull-to-refresh) tetiklediğinde çağrılır.
    func refresh() async {
        do {
            let lines = try await repository.fetchLines(forceRefresh: true)
            state = .loaded(lines)
        } catch {
            // Yenileme başarısızsa mevcut veriyi koru; yalnızca veri yoksa hata göster.
            if allLines.isEmpty {
                state = .failed(NetworkError.map(error))
            }
        }
    }

    /// Tüm filtreleri temizler.
    func clearFilters() {
        selectedType = nil
        searchText = ""
    }
}
