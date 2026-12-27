//
//  StopListView.swift
//  KocaeliTransit
//
//  Bir yönün durak listesini, güzergâh çizgisi metaforuyla (dikey bağlantı
//  noktaları) gösteren bileşen.
//

import SwiftUI

/// Durakları sıralı biçimde, dikey bir güzergâh çizgisi üzerinde gösterir.
struct StopListView: View {
    let stops: [Stop]
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(stops.enumerated()), id: \.element.id) { index, stop in
                StopRow(
                    stop: stop,
                    color: color,
                    isFirst: index == 0,
                    isLast: index == stops.count - 1
                )
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(stops.count) duraklı güzergâh")
    }
}

/// Tek bir durak satırı ve güzergâh çizgisi parçası.
private struct StopRow: View {
    let stop: Stop
    let color: Color
    let isFirst: Bool
    let isLast: Bool

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            VStack(spacing: 0) {
                Rectangle()
                    .fill(isFirst ? Color.clear : color)
                    .frame(width: 3, height: 12)

                Circle()
                    .fill(color)
                    .frame(width: 14, height: 14)
                    .overlay(Circle().stroke(Color(.systemBackground), lineWidth: 3))

                Rectangle()
                    .fill(isLast ? Color.clear : color)
                    .frame(width: 3)
                    .frame(maxHeight: .infinity)
            }
            .frame(width: 16)

            VStack(alignment: .leading, spacing: 2) {
                Text(stop.name)
                    .font(.subheadline.weight(isFirst || isLast ? .semibold : .regular))
                    .foregroundStyle(.primary)
                if isFirst {
                    Text("Başlangıç")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                } else if isLast {
                    Text("Son durak")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.bottom, Theme.Spacing.md)

            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(stop.order + 1). durak: \(stop.name)")
    }
}

#Preview {
    ScrollView {
        StopListView(stops: SampleData.line1.outboundDirection?.stops ?? [], color: .green)
            .padding()
    }
}
