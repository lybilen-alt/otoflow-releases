//
//  DecodingTests.swift
//  KocaeliTransitTests
//
//  Esnek `Codable` çözümlemesinin farklı sunucu alan adlarıyla çalıştığını
//  doğrulayan testler.
//

import Testing
import Foundation
@testable import KocaeliTransit

@Suite("JSON çözümleme")
struct DecodingTests {

    @Test("Standart alan adlarıyla çözümlenir")
    func decodesStandardFields() throws {
        let json = """
        {
          "id": "42",
          "number": "42",
          "name": "Test Hattı",
          "type": "bus",
          "length_km": 5.5,
          "duration_min": 20,
          "directions": [
            {
              "kind": "outbound",
              "title": "A → B",
              "stops": [
                { "id": "s1", "name": "A", "order": 0, "latitude": 40.76, "longitude": 29.94 },
                { "id": "s2", "name": "B", "order": 1, "lat": 40.77, "lng": 29.95 }
              ],
              "schedule": { "weekday": ["07:00"], "saturday": [], "sunday": [] }
            }
          ]
        }
        """.data(using: .utf8)!

        let line = try JSONDecoder().decode(BusLine.self, from: json)
        #expect(line.number == "42")
        #expect(line.name == "Test Hattı")
        #expect(line.type == .bus)
        #expect(line.lengthKilometers == 5.5)
        #expect(line.directions.count == 1)
        #expect(line.directions[0].stops.count == 2)
        // İkinci durak alternatif "lat/lng" alanlarından çözülmeli.
        #expect(line.directions[0].stops[1].latitude == 40.77)
    }

    @Test("Alternatif alan adları (code/title/routes) çözümlenir")
    func decodesAlternativeFields() throws {
        let json = """
        {
          "code": "B7",
          "title": "Alternatif Hat",
          "routes": []
        }
        """.data(using: .utf8)!

        let line = try JSONDecoder().decode(BusLine.self, from: json)
        #expect(line.number == "B7")
        #expect(line.name == "Alternatif Hat")
        // id verilmediğinde numaradan türetilir.
        #expect(line.id == "B7")
    }

    @Test("Hat listesi dizisi çözümlenir")
    func decodesArray() throws {
        let json = """
        [
          { "number": "1", "name": "Bir" },
          { "number": "2", "name": "İki" }
        ]
        """.data(using: .utf8)!

        let lines = try JSONDecoder().decode([BusLine].self, from: json)
        #expect(lines.count == 2)
        #expect(lines[0].type == .bus) // varsayılan tür
    }
}
