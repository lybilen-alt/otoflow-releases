//
//  TypeFilterBar.swift
//  KocaeliTransit
//
//  Ulaşım türüne göre filtreleme için yatay kaydırılabilir çip (chip) çubuğu.
//

import SwiftUI

/// Ulaşım türü filtre çubuğu.
struct TypeFilterBar: View {
    let types: [TransitType]
    @Binding var selectedType: TransitType?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Theme.Spacing.sm) {
                FilterChip(
                    title: "Tümü",
                    systemImage: "square.grid.2x2",
                    isSelected: selectedType == nil,
                    color: .accentColor
                ) {
                    withAnimation(.snappy) { selectedType = nil }
                }

                ForEach(types) { type in
                    FilterChip(
                        title: type.displayName,
                        systemImage: type.systemImageName,
                        isSelected: selectedType == type,
                        color: Theme.Colors.color(for: type)
                    ) {
                        withAnimation(.snappy) {
                            selectedType = (selectedType == type) ? nil : type
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.lg)
        }
        .scrollClipDisabled()
    }
}

/// Tek bir filtre çipi.
private struct FilterChip: View {
    let title: String
    let systemImage: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.sm)
                .background {
                    Capsule()
                        .fill(isSelected ? color : Color(.secondarySystemFill))
                }
                .foregroundStyle(isSelected ? .white : .primary)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? [.isSelected, .isButton] : .isButton)
    }
}

#Preview {
    TypeFilterBar(types: TransitType.allCases, selectedType: .constant(.bus))
}
