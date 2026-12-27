//
//  Theme.swift
//  KocaeliTransit
//
//  Uygulama genelinde tutarlı bir görsel dil sağlayan tasarım belirteçleri
//  (design tokens): renkler, boşluklar, köşe yarıçapları ve gölgeler.
//

import SwiftUI

/// Uygulamanın merkezi tasarım sistemi.
enum Theme {

    // MARK: - Renkler

    enum Colors {
        /// Ana marka rengi (Kocaeli kurumsal yeşili tonu).
        static let brand = Color("BrandColor", bundle: .main)
        /// Marka rengi bulunamazsa kullanılacak yedek.
        static let accent = Color.accentColor

        /// Ulaşım türüne göre renk üretir.
        static func color(for type: TransitType) -> Color {
            switch type {
            case .bus: .green
            case .tram: .orange
            case .ferry: .blue
            case .metro: .purple
            case .minibus: .teal
            }
        }
    }

    // MARK: - Boşluklar

    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
    }

    // MARK: - Köşe yarıçapları

    enum Radius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let pill: CGFloat = 999
    }

    // MARK: - Gölgeler

    enum Shadow {
        static let card = ShadowStyle(color: .black.opacity(0.08), radius: 8, x: 0, y: 2)
    }

    struct ShadowStyle {
        let color: Color
        let radius: CGFloat
        let x: CGFloat
        let y: CGFloat
    }
}

// MARK: - Kart görünüm biçimlendiricisi

extension View {
    /// İçeriği standart bir kart yüzeyine sarar.
    func cardStyle() -> some View {
        self
            .padding(Theme.Spacing.lg)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.lg, style: .continuous)
                    .fill(Color(.secondarySystemGroupedBackground))
            )
            .shadow(
                color: Theme.Shadow.card.color,
                radius: Theme.Shadow.card.radius,
                x: Theme.Shadow.card.x,
                y: Theme.Shadow.card.y
            )
    }
}
