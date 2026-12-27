//
//  Stop.swift
//  KocaeliTransit
//
//  Bir durağı temsil eden değer tipi. Harita katmanında koordinatlarıyla
//  birlikte kullanılır.
//

import Foundation
import CoreLocation

/// Güzergâh üzerindeki tek bir durak.
struct Stop: Identifiable, Codable, Hashable, Sendable {

    /// Durağın benzersiz kimliği. Kaynak veride yoksa ad + sıra numarasından türetilir.
    let id: String

    /// Durak adı (örn. "SEKAPARK", "OTOGAR").
    let name: String

    /// Güzergâh üzerindeki sıra numarası (0'dan başlar).
    let order: Int

    /// Enlem. Kaynak veride koordinat yoksa `nil`.
    let latitude: Double?

    /// Boylam. Kaynak veride koordinat yoksa `nil`.
    let longitude: Double?

    /// Harita entegrasyonu için `CLLocationCoordinate2D`. Koordinat yoksa `nil`.
    var coordinate: CLLocationCoordinate2D? {
        guard let latitude, let longitude else { return nil }
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    /// Koordinatı olan bir durak mı?
    var hasCoordinate: Bool { latitude != nil && longitude != nil }

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case title
        case order
        case sequence
        case latitude
        case lat
        case longitude
        case lng
        case lon
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let name = try container.decodeIfPresent(String.self, forKey: .name)
            ?? container.decodeIfPresent(String.self, forKey: .title)
            ?? ""
        self.name = name

        let order = try container.decodeIfPresent(Int.self, forKey: .order)
            ?? container.decodeIfPresent(Int.self, forKey: .sequence)
            ?? 0
        self.order = order

        self.id = try container.decodeIfPresent(String.self, forKey: .id) ?? "\(name)-\(order)"

        self.latitude = try container.decodeIfPresent(Double.self, forKey: .latitude)
            ?? container.decodeIfPresent(Double.self, forKey: .lat)
        self.longitude = try container.decodeIfPresent(Double.self, forKey: .longitude)
            ?? container.decodeIfPresent(Double.self, forKey: .lng)
            ?? container.decodeIfPresent(Double.self, forKey: .lon)
    }

    init(
        id: String,
        name: String,
        order: Int,
        latitude: Double? = nil,
        longitude: Double? = nil
    ) {
        self.id = id
        self.name = name
        self.order = order
        self.latitude = latitude
        self.longitude = longitude
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(order, forKey: .order)
        try container.encodeIfPresent(latitude, forKey: .latitude)
        try container.encodeIfPresent(longitude, forKey: .longitude)
    }
}
