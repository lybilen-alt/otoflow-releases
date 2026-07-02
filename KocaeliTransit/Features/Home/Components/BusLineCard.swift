//
//  BusLineCard.swift
//  KocaeliTransit
//
//  Ana sayfada bir hattı kart biçiminde gösteren bileşen. Hat rozeti, adı,
//  güzergâh özeti ve favori düğmesini içerir.
//

import SwiftUI

/// Tek bir hattı temsil eden kart.
struct BusLineCard: View {
    let line: BusLine
    let isFavorite: Bool
    let onToggleFavorite: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            LineBadge(number: line.number, type: line.type)

            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(line.name)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(2)

                if let direction = line.outboundDirection {
                    Label(direction.title, systemImage: "arrow.triangle.swap")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                HStack(spacing: Theme.Spacing.md) {
                    if let duration = line.estimatedDurationMinutes {
                        metaLabel("clock", "\(duration) dk")
                    }
                    if let length = line.lengthKilometers {
                        metaLabel("ruler", String(format: "%.1f km", length))
                    }
                    metaLabel("mappin.and.ellipse", "\(line.allStops.count) durak")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)

            Button(action: onToggleFavorite) {
                Image(systemName: isFavorite ? "star.fill" : "star")
                    .font(.title3)
                    .foregroundStyle(isFavorite ? .yellow : .secondary)
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isFavorite ? "Favorilerden çıkar" : "Favorilere ekle")
        }
        .cardStyle()
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func metaLabel(_ symbol: String, _ text: String) -> some View {
        Label(text, systemImage: symbol)
            .labelStyle(.titleAndIcon)
    }
}

#Preview {
    BusLineCard(line: SampleData.line1, isFavorite: true, onToggleFavorite: {})
        .padding()
}
