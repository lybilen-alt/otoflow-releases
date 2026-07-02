//
//  Schedule.swift
//  KocaeliTransit
//
//  Bir yönün sefer saatlerini gün tipine (hafta içi / cumartesi / pazar)
//  göre gruplayan model.
//

import Foundation

/// Bir güzergâh yönüne ait sefer saatleri.
struct Schedule: Codable, Hashable, Sendable {

    /// Gün tipine göre kalkış saatleri.
    let departures: [DayType: [String]]

    /// Verilen gün tipi için kalkış saatlerini döndürür.
    func departures(for dayType: DayType) -> [String] {
        departures[dayType] ?? []
    }

    /// Bugün için geçerli gün tipini kullanarak bir sonraki kalkışı bulur.
    /// - Parameter now: Referans zaman (varsayılan: şimdi).
    /// - Returns: "HH:mm" biçiminde bir sonraki kalkış; bulunamazsa `nil`.
    func nextDeparture(after now: Date = Date(), calendar: Calendar = .current) -> String? {
        let dayType = DayType(date: now, calendar: calendar)
        let times = departures(for: dayType).sorted()
        let currentMinutes = calendar.component(.hour, from: now) * 60
            + calendar.component(.minute, from: now)

        for time in times {
            let parts = time.split(separator: ":")
            guard parts.count == 2,
                  let hour = Int(parts[0]),
                  let minute = Int(parts[1]) else { continue }
            if hour * 60 + minute >= currentMinutes {
                return time
            }
        }
        return times.first // gün bittiyse ertesi günün ilk seferi
    }

    enum CodingKeys: String, CodingKey {
        case weekday
        case saturday
        case sunday
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        var result: [DayType: [String]] = [:]
        result[.weekday] = try container.decodeIfPresent([String].self, forKey: .weekday) ?? []
        result[.saturday] = try container.decodeIfPresent([String].self, forKey: .saturday) ?? []
        result[.sunday] = try container.decodeIfPresent([String].self, forKey: .sunday) ?? []
        self.departures = result
    }

    init(departures: [DayType: [String]]) {
        self.departures = departures
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(departures[.weekday] ?? [], forKey: .weekday)
        try container.encode(departures[.saturday] ?? [], forKey: .saturday)
        try container.encode(departures[.sunday] ?? [], forKey: .sunday)
    }
}

/// Sefer saatlerinin geçerli olduğu gün tipi.
enum DayType: String, Codable, CaseIterable, Identifiable, Sendable {
    case weekday    // hafta içi
    case saturday   // cumartesi
    case sunday     // pazar

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .weekday: "Hafta İçi"
        case .saturday: "Cumartesi"
        case .sunday: "Pazar"
        }
    }

    /// Verilen tarihe karşılık gelen gün tipini üretir.
    init(date: Date, calendar: Calendar = .current) {
        switch calendar.component(.weekday, from: date) {
        case 7: self = .saturday
        case 1: self = .sunday
        default: self = .weekday
        }
    }
}
