//
//  LineDetailViewModel.swift
//  KocaeliTransit
//
//  Hat detay ekranının durumunu yöneten görünüm modeli. Seçili yön, seçili
//  sefer günü ve güncel hat verisini takip eder.
//

import Foundation
import Observation

@MainActor
@Observable
final class LineDetailViewModel {

    private let repository: TransitRepositoryProtocol

    /// Gösterilen hat. Detay ekranı açıldığında listeden gelen veriyle başlar,
    /// arka planda depodan tazelenebilir.
    private(set) var line: BusLine

    /// Kullanıcının seçtiği güzergâh yönü.
    var selectedDirectionID: String

    /// Sefer saatleri için seçili gün tipi.
    var selectedDayType: DayType

    init(line: BusLine, repository: TransitRepositoryProtocol) {
        self.repository = repository
        self.line = line
        self.selectedDirectionID = line.directions.first?.id ?? ""
        self.selectedDayType = DayType(date: .now)
    }

    /// Şu anda seçili olan yön.
    var selectedDirection: RouteDirection? {
        line.directions.first { $0.id == selectedDirectionID } ?? line.directions.first
    }

    /// Seçili yönün seçili gün için sefer saatleri.
    var departures: [String] {
        (selectedDirection?.schedule?.departures(for: selectedDayType) ?? []).sorted()
    }

    /// Seçili yön için bir sonraki kalkış saati.
    var nextDeparture: String? {
        selectedDirection?.schedule?.nextDeparture()
    }

    /// Detay verisini depodan tazeler (sefer saatleri/durak güncel kalsın diye).
    func refreshDetail() async {
        guard let refreshed = try? await repository.fetchLine(id: line.id) else { return }
        line = refreshed
        if !line.directions.contains(where: { $0.id == selectedDirectionID }) {
            selectedDirectionID = line.directions.first?.id ?? ""
        }
    }
}
