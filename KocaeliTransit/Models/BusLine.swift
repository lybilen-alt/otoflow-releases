//
//  BusLine.swift
//  KocaeliTransit
//
//  Kocaeli Büyükşehir Belediyesi toplu taşıma hattını temsil eden çekirdek
//  domain modeli. Ağdan gelen JSON verisi `Codable` üzerinden bu tipe
//  eşlenir; uygulama içindeki tüm katmanlar bu değer tipini kullanır.
//

import Foundation

/// Bir toplu taşıma hattının tüm bilgilerini taşıyan değer tipi.
///
/// Model, sunucudan gelen alan adları değişse bile geriye dönük uyumlu
/// kalabilmek için esnek `CodingKeys` tanımlar ve zorunlu olmayan alanları
/// `Optional` olarak modeller.
struct BusLine: Identifiable, Codable, Hashable, Sendable {

    /// Kararlı benzersiz kimlik. Sunucu bir kimlik sağlamazsa hat numarası
    /// kullanılarak türetilir; böylece liste ve favori eşleştirmeleri kararlı olur.
    let id: String

    /// Kullanıcıya gösterilen hat numarası (örn. "1", "12", "B10").
    let number: String

    /// Hattın tam adı / başlangıç–bitiş açıklaması.
    let name: String

    /// Hattın ait olduğu ulaşım türü (otobüs, tramvay vb.).
    let type: TransitType

    /// Gidiş ve dönüş yönlerini içeren güzergâh bilgisi.
    let directions: [RouteDirection]

    /// Hattın toplam uzunluğu (kilometre). Kaynak veride yoksa `nil`.
    let lengthKilometers: Double?

    /// Uçtan uca tahmini yolculuk süresi (dakika). Kaynak veride yoksa `nil`.
    let estimatedDurationMinutes: Int?

    /// Resmi Kocaeli Büyükşehir Belediyesi sayfasındaki hat detay adresi.
    let sourceURL: URL?

    // MARK: - Türetilmiş özellikler

    /// Aramada ve sıralamada kullanmak için hat numarasının sayısal karşılığı.
    /// "B10" gibi harf içeren numaralarda yalnızca rakamlar dikkate alınır.
    var numericValue: Int {
        let digits = number.filter(\.isNumber)
        return Int(digits) ?? Int.max
    }

    /// Gidiş yönü (ilk `.outbound`); yoksa mevcut ilk yön.
    var outboundDirection: RouteDirection? {
        directions.first { $0.kind == .outbound } ?? directions.first
    }

    /// Dönüş yönü (ilk `.inbound`); yoksa `nil`.
    var inboundDirection: RouteDirection? {
        directions.first { $0.kind == .inbound }
    }

    /// Hatta ait tüm duraklar (yön farkı gözetmeksizin, tekilleştirilmiş).
    ///
    /// Aynı fiziksel durak gidiş ve dönüşte farklı kimlik taşıyabildiğinden,
    /// kimliğin yanı sıra ad ve konum birlikteliğine de bakılır.
    var allStops: [Stop] {
        struct Place: Hashable {
            let name: String
            let latitude: Double?
            let longitude: Double?
        }

        var seenIDs = Set<String>()
        var seenPlaces = Set<Place>()
        var result: [Stop] = []
        for direction in directions {
            for stop in direction.stops {
                let place = Place(name: stop.name, latitude: stop.latitude, longitude: stop.longitude)
                let isNewID = seenIDs.insert(stop.id).inserted
                let isNewPlace = seenPlaces.insert(place).inserted
                if isNewID && isNewPlace {
                    result.append(stop)
                }
            }
        }
        return result
    }

    // MARK: - Codable

    enum CodingKeys: String, CodingKey {
        case id
        case number
        case code            // bazı kaynaklarda "code" alanı numara için kullanılır
        case name
        case title           // alternatif isim alanı
        case type
        case directions
        case routes          // alternatif güzergâh alanı
        case lengthKilometers = "length_km"
        case estimatedDurationMinutes = "duration_min"
        case sourceURL = "source_url"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        let number = try container.decodeIfPresent(String.self, forKey: .number)
            ?? container.decodeIfPresent(String.self, forKey: .code)
            ?? ""
        self.number = number

        self.name = try container.decodeIfPresent(String.self, forKey: .name)
            ?? container.decodeIfPresent(String.self, forKey: .title)
            ?? ""

        self.id = try container.decodeIfPresent(String.self, forKey: .id) ?? number

        // Bilinmeyen bir tür değeri gelirse çözümleme başarısız olmasın diye
        // esnek çözümleme yapılır; tanınmayan tür varsayılan olarak otobüs sayılır.
        self.type = (try? container.decode(TransitType.self, forKey: .type)) ?? .bus

        self.directions = try container.decodeIfPresent([RouteDirection].self, forKey: .directions)
            ?? container.decodeIfPresent([RouteDirection].self, forKey: .routes)
            ?? []

        self.lengthKilometers = try container.decodeIfPresent(Double.self, forKey: .lengthKilometers)
        self.estimatedDurationMinutes = try container.decodeIfPresent(Int.self, forKey: .estimatedDurationMinutes)
        self.sourceURL = try container.decodeIfPresent(URL.self, forKey: .sourceURL)
    }

    /// Örnek veri ve testler için doğrudan bellek içi kurucu.
    init(
        id: String,
        number: String,
        name: String,
        type: TransitType = .bus,
        directions: [RouteDirection] = [],
        lengthKilometers: Double? = nil,
        estimatedDurationMinutes: Int? = nil,
        sourceURL: URL? = nil
    ) {
        self.id = id
        self.number = number
        self.name = name
        self.type = type
        self.directions = directions
        self.lengthKilometers = lengthKilometers
        self.estimatedDurationMinutes = estimatedDurationMinutes
        self.sourceURL = sourceURL
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(number, forKey: .number)
        try container.encode(name, forKey: .name)
        try container.encode(type, forKey: .type)
        try container.encode(directions, forKey: .directions)
        try container.encodeIfPresent(lengthKilometers, forKey: .lengthKilometers)
        try container.encodeIfPresent(estimatedDurationMinutes, forKey: .estimatedDurationMinutes)
        try container.encodeIfPresent(sourceURL, forKey: .sourceURL)
    }
}

/// Toplu taşıma aracının türü. `rawValue` ağ verisiyle uyumludur.
enum TransitType: String, Codable, CaseIterable, Identifiable, Sendable {
    case bus
    case tram
    case ferry
    case metro
    case minibus

    var id: String { rawValue }

    /// Kullanıcıya gösterilecek Türkçe ad.
    var displayName: String {
        switch self {
        case .bus: "Otobüs"
        case .tram: "Tramvay"
        case .ferry: "Vapur"
        case .metro: "Metro"
        case .minibus: "Minibüs"
        }
    }

    /// Türü temsil eden SF Symbol adı.
    var systemImageName: String {
        switch self {
        case .bus: "bus.fill"
        case .tram: "tram.fill"
        case .ferry: "ferry.fill"
        case .metro: "tram.tunnel.fill"
        case .minibus: "bus.doubledecker.fill"
        }
    }
}
