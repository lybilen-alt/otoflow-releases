//
//  ScheduleTests.swift
//  KocaeliTransitTests
//
//  Sefer saatleri mantığının birim testleri.
//

import Testing
import Foundation
@testable import KocaeliTransit

@Suite("Sefer saatleri")
struct ScheduleTests {

    private func makeCalendar() -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Istanbul")!
        return calendar
    }

    @Test("Gün tipi tarihe göre doğru belirlenir")
    func dayTypeFromDate() {
        let calendar = makeCalendar()
        // 4 Temmuz 2026 Cumartesi
        let saturday = calendar.date(from: DateComponents(year: 2026, month: 7, day: 4))!
        // 5 Temmuz 2026 Pazar
        let sunday = calendar.date(from: DateComponents(year: 2026, month: 7, day: 5))!
        // 6 Temmuz 2026 Pazartesi
        let monday = calendar.date(from: DateComponents(year: 2026, month: 7, day: 6))!

        #expect(DayType(date: saturday, calendar: calendar) == .saturday)
        #expect(DayType(date: sunday, calendar: calendar) == .sunday)
        #expect(DayType(date: monday, calendar: calendar) == .weekday)
    }

    @Test("Sıradaki kalkış geçerli saatten sonrasını döndürür")
    func nextDepartureAfterTime() {
        let schedule = Schedule(departures: [
            .weekday: ["07:00", "08:00", "09:00"]
        ])
        let calendar = makeCalendar()
        // Pazartesi 07:30
        let now = calendar.date(from: DateComponents(year: 2026, month: 7, day: 6, hour: 7, minute: 30))!
        #expect(schedule.nextDeparture(after: now, calendar: calendar) == "08:00")
    }

    @Test("Gün bittiğinde ertesi günün ilk seferine döner")
    func nextDepartureWrapsAround() {
        let schedule = Schedule(departures: [
            .weekday: ["07:00", "08:00"]
        ])
        let calendar = makeCalendar()
        // Pazartesi 23:00 — bugün sefer kalmadı
        let now = calendar.date(from: DateComponents(year: 2026, month: 7, day: 6, hour: 23, minute: 0))!
        #expect(schedule.nextDeparture(after: now, calendar: calendar) == "07:00")
    }

    @Test("Codable ile kodlanıp çözülebilir")
    func scheduleRoundTrip() throws {
        let schedule = Schedule(departures: [
            .weekday: ["07:00"],
            .saturday: ["08:00"],
            .sunday: ["09:00"]
        ])
        let data = try JSONEncoder().encode(schedule)
        let decoded = try JSONDecoder().decode(Schedule.self, from: data)
        #expect(decoded.departures(for: .weekday) == ["07:00"])
        #expect(decoded.departures(for: .saturday) == ["08:00"])
        #expect(decoded.departures(for: .sunday) == ["09:00"])
    }
}
