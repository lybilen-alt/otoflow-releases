//
//  ScheduleView.swift
//  KocaeliTransit
//
//  Seçili yön ve gün tipine göre sefer saatlerini ızgara biçiminde gösteren
//  bileşen. Bir sonraki kalkış vurgulanır.
//

import SwiftUI

/// Sefer saatlerini gösteren ızgara.
struct ScheduleView: View {
    let departures: [String]
    let nextDeparture: String?
    let color: Color

    private let columns = [GridItem(.adaptive(minimum: 64), spacing: Theme.Spacing.sm)]

    var body: some View {
        if departures.isEmpty {
            Text("Bu gün için sefer bilgisi bulunmuyor.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                ForEach(departures, id: \.self) { time in
                    let isNext = time == nextDeparture
                    Text(time)
                        .font(.subheadline.weight(isNext ? .bold : .regular))
                        .monospacedDigit()
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Theme.Spacing.sm)
                        .background {
                            RoundedRectangle(cornerRadius: Theme.Radius.sm, style: .continuous)
                                .fill(isNext ? color.opacity(0.9) : Color(.tertiarySystemFill))
                        }
                        .foregroundStyle(isNext ? .white : .primary)
                        .accessibilityLabel(isNext ? "Sıradaki sefer \(time)" : time)
                }
            }
        }
    }
}

#Preview {
    ScheduleView(
        departures: ["06:30", "07:00", "07:30", "08:00", "08:45"],
        nextDeparture: "07:30",
        color: .green
    )
    .padding()
}
