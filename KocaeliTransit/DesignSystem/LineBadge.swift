//
//  LineBadge.swift
//  KocaeliTransit
//
//  Hat numarasını renkli, yuvarlak bir rozet içinde gösteren yeniden
//  kullanılabilir bileşen. Liste, detay ve favori ekranlarında kullanılır.
//

import SwiftUI

/// Hat numarasını ve türünü görsel bir rozet olarak sunar.
struct LineBadge: View {
    let number: String
    let type: TransitType
    var size: CGFloat = 52

    var body: some View {
        Text(number)
            .font(.system(size: size * 0.34, weight: .bold, design: .rounded))
            .minimumScaleFactor(0.5)
            .lineLimit(1)
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous)
                    .fill(Theme.Colors.color(for: type).gradient)
            )
            .overlay(alignment: .bottomTrailing) {
                Image(systemName: type.systemImageName)
                    .font(.system(size: size * 0.2))
                    .foregroundStyle(.white)
                    .padding(3)
                    .background(.black.opacity(0.18), in: Circle())
                    .padding(2)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(type.displayName) hattı \(number)")
    }
}

#Preview {
    HStack(spacing: 16) {
        LineBadge(number: "1", type: .bus)
        LineBadge(number: "T1", type: .tram)
        LineBadge(number: "B10", type: .ferry)
    }
    .padding()
}
