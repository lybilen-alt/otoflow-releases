//
//  FavoritesViewModel.swift
//  KocaeliTransit
//
//  Favori hatların tam veri karşılıklarını depodan çözümleyen görünüm modeli.
//  SwiftData yalnızca hafif favori kayıtlarını tutar; detay için tam `BusLine`
//  burada eşleştirilir.
//

import Foundation
import Observation

@MainActor
@Observable
final class FavoritesViewModel {

    private let repository: TransitRepositoryProtocol

    /// Hat kimliğinden tam `BusLine`'a eşleme.
    private(set) var linesByID: [String: BusLine] = [:]

    init(repository: TransitRepositoryProtocol) {
        self.repository = repository
    }

    /// Tüm hatları yükleyip kimliğe göre indeksler.
    func loadLines() async {
        guard let lines = try? await repository.fetchLines() else { return }
        linesByID = Dictionary(uniqueKeysWithValues: lines.map { ($0.id, $0) })
    }

    /// Bir favori kaydına karşılık gelen tam hattı döndürür.
    func line(for favorite: FavoriteLine) -> BusLine? {
        linesByID[favorite.lineID]
    }
}
