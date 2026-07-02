//
//  RouteDirection.swift
//  KocaeliTransit
//
//  Bir hattın tek bir yönünü (gidiş veya dönüş) temsil eder. Durak listesi,
//  sefer saatleri ve güzergâh çizgisini bir arada tutar.
//

import Foundation
import CoreLocation

/// Hattın gidiş ya da dönüş yönü.
struct RouteDirection: Identifiable, Codable, Hashable, Sendable {

    let id: String

    /// Yönün türü (gidiş / dönüş).
    let kind: DirectionKind

    /// Yönün açıklaması (örn. "SEKAPARK → OTOGAR").
    let title: String

    /// Bu yöndeki duraklar, sıralı.
    let stops: [Stop]

    /// Bu yöne ait sefer saatleri.
    let schedule: Schedule?

    /// Harita üzerinde çizilecek güzergâh çizgisinin koordinatları.
    /// Kaynak veride yoksa, koordinatı olan duraklardan türetilir.
    var polyline: [CLLocationCoordinate2D] {
        stops.compactMap(\.coordinate)
    }

    enum CodingKeys: String, CodingKey {
        case id
        case kind
        case direction
        case title
        case name
        case stops
        case schedule
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.kind = (try? container.decode(DirectionKind.self, forKey: .kind))
            ?? (try? container.decode(DirectionKind.self, forKey: .direction))
            ?? .outbound
        let title = try container.decodeIfPresent(String.self, forKey: .title)
            ?? container.decodeIfPresent(String.self, forKey: .name)
            ?? ""
        self.title = title
        self.id = try container.decodeIfPresent(String.self, forKey: .id) ?? "\(kind.rawValue)-\(title)"
        self.stops = try container.decodeIfPresent([Stop].self, forKey: .stops) ?? []
        self.schedule = try container.decodeIfPresent(Schedule.self, forKey: .schedule)
    }

    init(
        id: String,
        kind: DirectionKind,
        title: String,
        stops: [Stop],
        schedule: Schedule? = nil
    ) {
        self.id = id
        self.kind = kind
        self.title = title
        self.stops = stops
        self.schedule = schedule
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(kind, forKey: .kind)
        try container.encode(title, forKey: .title)
        try container.encode(stops, forKey: .stops)
        try container.encodeIfPresent(schedule, forKey: .schedule)
    }
}

/// Güzergâh yönü.
enum DirectionKind: String, Codable, CaseIterable, Identifiable, Sendable {
    case outbound   // gidiş
    case inbound    // dönüş

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .outbound: "Gidiş"
        case .inbound: "Dönüş"
        }
    }

    var systemImageName: String {
        switch self {
        case .outbound: "arrow.right.circle.fill"
        case .inbound: "arrow.left.circle.fill"
        }
    }
}
