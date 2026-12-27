//
//  ModelTests.swift
//  KocaeliTransitTests
//
//  Çekirdek domain modellerinin ve arama/sıralama mantığının birim testleri.
//

import Testing
import Foundation
@testable import KocaeliTransit

@Suite("Model ve arama mantığı")
struct ModelTests {

    @Test("Hat numarası sayısal değere doğru çevrilir")
    func numericValueParsing() {
        #expect(SampleData.line1.numericValue == 1)
        #expect(SampleData.line10.numericValue == 10)
        #expect(BusLine(id: "x", number: "B10", name: "").numericValue == 10)
        #expect(BusLine(id: "x", number: "ABC", name: "").numericValue == Int.max)
    }

    @Test("Arama numaraya göre eşleşir")
    func searchMatchesNumber() {
        #expect(SampleData.line1.matches(searchTerm: "1"))
        #expect(SampleData.line10.matches(searchTerm: "10"))
    }

    @Test("Arama isme göre eşleşir")
    func searchMatchesName() {
        #expect(SampleData.line1.matches(searchTerm: "otogar"))
        #expect(SampleData.line10.matches(searchTerm: "gölcük"))
    }

    @Test("Arama durak ismine göre eşleşir")
    func searchMatchesStop() {
        #expect(SampleData.line1.matches(searchTerm: "sekapark"))
    }

    @Test("Türkçe karakterler aramada normalleştirilir")
    func turkishCharacterNormalization() {
        #expect(SampleData.line10.matches(searchTerm: "golcuk"))
        #expect(SampleData.line10.matches(searchTerm: "GÖLCÜK"))
    }

    @Test("Boş arama tüm hatlarla eşleşir")
    func emptySearchMatchesAll() {
        #expect(SampleData.line1.matches(searchTerm: ""))
        #expect(SampleData.line1.matches(searchTerm: "   "))
    }

    @Test("allStops yinelenen durakları tekilleştirir")
    func allStopsDeduplicated() {
        // Hat 1'de gidiş ve dönüş aynı durakları içerir; tekilleştirilmeli.
        let uniqueNames = Set(SampleData.line1.allStops.map(\.name))
        #expect(SampleData.line1.allStops.count == uniqueNames.count)
    }
}
