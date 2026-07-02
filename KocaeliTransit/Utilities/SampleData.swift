//
//  SampleData.swift
//  KocaeliTransit
//
//  Uygulamanın çevrimdışı çalışabilmesi, SwiftUI önizlemeleri ve testler için
//  Kocaeli'ye ait gerçekçi örnek hat verileri. Gerçek veri kaynağı erişilebilir
//  olduğunda bu veriler otomatik olarak güncellenenlerle değiştirilir.
//
//  Koordinatlar Kocaeli (İzmit) merkez bölgesine ait yaklaşık gerçek
//  konumlardır.
//

import Foundation

/// Örnek/yedek (fallback) hat verilerini sağlayan yardımcı tip.
enum SampleData {

    /// Uygulama genelinde kullanılan örnek hat listesi.
    static let lines: [BusLine] = [
        line1, line10, line12, line23, tram1
    ]

    // MARK: - Hat 1

    static let line1 = BusLine(
        id: "1",
        number: "1",
        name: "Sekapark – Otogar",
        type: .bus,
        directions: [
            RouteDirection(
                id: "1-out",
                kind: .outbound,
                title: "Sekapark → Otogar",
                stops: [
                    Stop(id: "1-out-0", name: "Sekapark", order: 0, latitude: 40.7690, longitude: 29.9430),
                    Stop(id: "1-out-1", name: "Fuar", order: 1, latitude: 40.7712, longitude: 29.9481),
                    Stop(id: "1-out-2", name: "Cumhuriyet Meydanı", order: 2, latitude: 40.7654, longitude: 29.9408),
                    Stop(id: "1-out-3", name: "Halkevi", order: 3, latitude: 40.7681, longitude: 29.9335),
                    Stop(id: "1-out-4", name: "Yenişehir", order: 4, latitude: 40.7725, longitude: 29.9202),
                    Stop(id: "1-out-5", name: "Otogar", order: 5, latitude: 40.7783, longitude: 29.9101)
                ],
                schedule: Schedule(departures: [
                    .weekday: ["06:30", "07:00", "07:30", "08:00", "08:45", "09:30", "12:00", "17:30", "18:15", "19:00"],
                    .saturday: ["07:00", "08:00", "09:00", "12:00", "17:00", "18:30"],
                    .sunday: ["08:00", "10:00", "13:00", "17:00", "19:00"]
                ])
            ),
            RouteDirection(
                id: "1-in",
                kind: .inbound,
                title: "Otogar → Sekapark",
                stops: [
                    Stop(id: "1-in-0", name: "Otogar", order: 0, latitude: 40.7783, longitude: 29.9101),
                    Stop(id: "1-in-1", name: "Yenişehir", order: 1, latitude: 40.7725, longitude: 29.9202),
                    Stop(id: "1-in-2", name: "Halkevi", order: 2, latitude: 40.7681, longitude: 29.9335),
                    Stop(id: "1-in-3", name: "Cumhuriyet Meydanı", order: 3, latitude: 40.7654, longitude: 29.9408),
                    Stop(id: "1-in-4", name: "Fuar", order: 4, latitude: 40.7712, longitude: 29.9481),
                    Stop(id: "1-in-5", name: "Sekapark", order: 5, latitude: 40.7690, longitude: 29.9430)
                ],
                schedule: Schedule(departures: [
                    .weekday: ["07:15", "07:45", "08:15", "08:45", "09:30", "10:15", "12:45", "18:15", "19:00", "19:45"],
                    .saturday: ["07:45", "08:45", "09:45", "12:45", "17:45", "19:15"],
                    .sunday: ["08:45", "10:45", "13:45", "17:45", "19:45"]
                ])
            )
        ],
        lengthKilometers: 8.4,
        estimatedDurationMinutes: 32,
        sourceURL: URL(string: "https://www.kocaeli.bel.tr/hatlar/")
    )

    // MARK: - Hat 10

    static let line10 = BusLine(
        id: "10",
        number: "10",
        name: "İzmit – Gölcük",
        type: .bus,
        directions: [
            RouteDirection(
                id: "10-out",
                kind: .outbound,
                title: "İzmit → Gölcük",
                stops: [
                    Stop(id: "10-out-0", name: "İzmit Merkez", order: 0, latitude: 40.7654, longitude: 29.9408),
                    Stop(id: "10-out-1", name: "Yahya Kaptan", order: 1, latitude: 40.7601, longitude: 29.9012),
                    Stop(id: "10-out-2", name: "Bekirpaşa", order: 2, latitude: 40.7508, longitude: 29.8802),
                    Stop(id: "10-out-3", name: "Halıdere", order: 3, latitude: 40.7203, longitude: 29.8100),
                    Stop(id: "10-out-4", name: "Değirmendere", order: 4, latitude: 40.7101, longitude: 29.7802),
                    Stop(id: "10-out-5", name: "Gölcük Merkez", order: 5, latitude: 40.7183, longitude: 29.8188)
                ],
                schedule: Schedule(departures: [
                    .weekday: ["06:00", "06:40", "07:20", "08:00", "09:00", "10:30", "16:00", "17:00", "18:00", "19:30"],
                    .saturday: ["06:30", "07:30", "09:00", "11:00", "16:30", "18:30"],
                    .sunday: ["07:30", "09:30", "12:30", "16:30", "19:00"]
                ])
            ),
            RouteDirection(
                id: "10-in",
                kind: .inbound,
                title: "Gölcük → İzmit",
                stops: [
                    Stop(id: "10-in-0", name: "Gölcük Merkez", order: 0, latitude: 40.7183, longitude: 29.8188),
                    Stop(id: "10-in-1", name: "Değirmendere", order: 1, latitude: 40.7101, longitude: 29.7802),
                    Stop(id: "10-in-2", name: "Halıdere", order: 2, latitude: 40.7203, longitude: 29.8100),
                    Stop(id: "10-in-3", name: "Bekirpaşa", order: 3, latitude: 40.7508, longitude: 29.8802),
                    Stop(id: "10-in-4", name: "Yahya Kaptan", order: 4, latitude: 40.7601, longitude: 29.9012),
                    Stop(id: "10-in-5", name: "İzmit Merkez", order: 5, latitude: 40.7654, longitude: 29.9408)
                ],
                schedule: Schedule(departures: [
                    .weekday: ["07:00", "07:45", "08:30", "09:15", "10:15", "11:45", "17:00", "18:00", "19:15", "20:30"],
                    .saturday: ["07:30", "08:45", "10:15", "12:15", "17:45", "19:45"],
                    .sunday: ["08:45", "10:45", "13:45", "17:45", "20:00"]
                ])
            )
        ],
        lengthKilometers: 18.6,
        estimatedDurationMinutes: 45,
        sourceURL: URL(string: "https://www.kocaeli.bel.tr/hatlar/")
    )

    // MARK: - Hat 12

    static let line12 = BusLine(
        id: "12",
        number: "12",
        name: "Üniversite – Şehir Merkezi",
        type: .bus,
        directions: [
            RouteDirection(
                id: "12-out",
                kind: .outbound,
                title: "Üniversite → Merkez",
                stops: [
                    Stop(id: "12-out-0", name: "Kocaeli Üniversitesi", order: 0, latitude: 40.8215, longitude: 29.9210),
                    Stop(id: "12-out-1", name: "Umuttepe", order: 1, latitude: 40.8180, longitude: 29.9280),
                    Stop(id: "12-out-2", name: "Kabaoğlu", order: 2, latitude: 40.8001, longitude: 29.9350),
                    Stop(id: "12-out-3", name: "Kadıköy", order: 3, latitude: 40.7810, longitude: 29.9390),
                    Stop(id: "12-out-4", name: "Cumhuriyet Meydanı", order: 4, latitude: 40.7654, longitude: 29.9408)
                ],
                schedule: Schedule(departures: [
                    .weekday: ["07:00", "07:30", "08:00", "08:30", "09:00", "12:30", "16:30", "17:15", "18:00", "18:45"],
                    .saturday: ["08:00", "09:30", "11:00", "16:00", "18:00"],
                    .sunday: ["09:00", "11:00", "15:00", "18:00"]
                ])
            ),
            RouteDirection(
                id: "12-in",
                kind: .inbound,
                title: "Merkez → Üniversite",
                stops: [
                    Stop(id: "12-in-0", name: "Cumhuriyet Meydanı", order: 0, latitude: 40.7654, longitude: 29.9408),
                    Stop(id: "12-in-1", name: "Kadıköy", order: 1, latitude: 40.7810, longitude: 29.9390),
                    Stop(id: "12-in-2", name: "Kabaoğlu", order: 2, latitude: 40.8001, longitude: 29.9350),
                    Stop(id: "12-in-3", name: "Umuttepe", order: 3, latitude: 40.8180, longitude: 29.9280),
                    Stop(id: "12-in-4", name: "Kocaeli Üniversitesi", order: 4, latitude: 40.8215, longitude: 29.9210)
                ],
                schedule: Schedule(departures: [
                    .weekday: ["07:45", "08:15", "08:45", "09:15", "09:45", "13:15", "17:15", "18:00", "18:45", "19:30"],
                    .saturday: ["08:45", "10:15", "11:45", "16:45", "18:45"],
                    .sunday: ["09:45", "11:45", "15:45", "18:45"]
                ])
            )
        ],
        lengthKilometers: 11.2,
        estimatedDurationMinutes: 28,
        sourceURL: URL(string: "https://www.kocaeli.bel.tr/hatlar/")
    )

    // MARK: - Hat 23

    static let line23 = BusLine(
        id: "23",
        number: "23",
        name: "Derince – İzmit",
        type: .bus,
        directions: [
            RouteDirection(
                id: "23-out",
                kind: .outbound,
                title: "Derince → İzmit",
                stops: [
                    Stop(id: "23-out-0", name: "Derince İskele", order: 0, latitude: 40.7583, longitude: 29.8180),
                    Stop(id: "23-out-1", name: "Çınarlı", order: 1, latitude: 40.7620, longitude: 29.8450),
                    Stop(id: "23-out-2", name: "Yenikent", order: 2, latitude: 40.7660, longitude: 29.8900),
                    Stop(id: "23-out-3", name: "Cumhuriyet Meydanı", order: 3, latitude: 40.7654, longitude: 29.9408)
                ],
                schedule: Schedule(departures: [
                    .weekday: ["06:15", "07:00", "07:45", "08:30", "12:00", "16:45", "17:30", "18:15"],
                    .saturday: ["07:00", "08:30", "11:00", "17:00", "18:30"],
                    .sunday: ["08:00", "11:00", "16:00", "18:30"]
                ])
            ),
            RouteDirection(
                id: "23-in",
                kind: .inbound,
                title: "İzmit → Derince",
                stops: [
                    Stop(id: "23-in-0", name: "Cumhuriyet Meydanı", order: 0, latitude: 40.7654, longitude: 29.9408),
                    Stop(id: "23-in-1", name: "Yenikent", order: 1, latitude: 40.7660, longitude: 29.8900),
                    Stop(id: "23-in-2", name: "Çınarlı", order: 2, latitude: 40.7620, longitude: 29.8450),
                    Stop(id: "23-in-3", name: "Derince İskele", order: 3, latitude: 40.7583, longitude: 29.8180)
                ],
                schedule: Schedule(departures: [
                    .weekday: ["07:00", "07:45", "08:30", "09:15", "12:45", "17:30", "18:15", "19:00"],
                    .saturday: ["07:45", "09:15", "11:45", "17:45", "19:15"],
                    .sunday: ["08:45", "11:45", "16:45", "19:15"]
                ])
            )
        ],
        lengthKilometers: 12.8,
        estimatedDurationMinutes: 30,
        sourceURL: URL(string: "https://www.kocaeli.bel.tr/hatlar/")
    )

    // MARK: - Tramvay 1

    static let tram1 = BusLine(
        id: "T1",
        number: "T1",
        name: "Akçaray Tramvay Hattı",
        type: .tram,
        directions: [
            RouteDirection(
                id: "T1-out",
                kind: .outbound,
                title: "Sekapark → Otogar",
                stops: [
                    Stop(id: "T1-out-0", name: "Sekapark", order: 0, latitude: 40.7690, longitude: 29.9430),
                    Stop(id: "T1-out-1", name: "Halkevi", order: 1, latitude: 40.7681, longitude: 29.9335),
                    Stop(id: "T1-out-2", name: "Cumhuriyet", order: 2, latitude: 40.7654, longitude: 29.9408),
                    Stop(id: "T1-out-3", name: "Merkez Bankası", order: 3, latitude: 40.7700, longitude: 29.9250),
                    Stop(id: "T1-out-4", name: "Otogar", order: 4, latitude: 40.7783, longitude: 29.9101)
                ],
                schedule: Schedule(departures: [
                    .weekday: ["06:00", "06:15", "06:30", "06:45", "07:00", "07:15", "07:30", "18:00", "18:15", "18:30"],
                    .saturday: ["06:30", "06:50", "07:10", "07:30", "18:00", "18:30"],
                    .sunday: ["07:00", "07:30", "08:00", "18:00", "18:30"]
                ])
            ),
            RouteDirection(
                id: "T1-in",
                kind: .inbound,
                title: "Otogar → Sekapark",
                stops: [
                    Stop(id: "T1-in-0", name: "Otogar", order: 0, latitude: 40.7783, longitude: 29.9101),
                    Stop(id: "T1-in-1", name: "Merkez Bankası", order: 1, latitude: 40.7700, longitude: 29.9250),
                    Stop(id: "T1-in-2", name: "Cumhuriyet", order: 2, latitude: 40.7654, longitude: 29.9408),
                    Stop(id: "T1-in-3", name: "Halkevi", order: 3, latitude: 40.7681, longitude: 29.9335),
                    Stop(id: "T1-in-4", name: "Sekapark", order: 4, latitude: 40.7690, longitude: 29.9430)
                ],
                schedule: Schedule(departures: [
                    .weekday: ["06:20", "06:35", "06:50", "07:05", "07:20", "07:35", "07:50", "18:20", "18:35", "18:50"],
                    .saturday: ["06:50", "07:10", "07:30", "07:50", "18:20", "18:50"],
                    .sunday: ["07:20", "07:50", "08:20", "18:20", "18:50"]
                ])
            )
        ],
        lengthKilometers: 15.5,
        estimatedDurationMinutes: 40,
        sourceURL: URL(string: "https://www.kocaeli.bel.tr/hatlar/")
    )
}
