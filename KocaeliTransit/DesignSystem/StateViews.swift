//
//  StateViews.swift
//  KocaeliTransit
//
//  Yükleniyor, hata ve boş durum ekranlarını temsil eden yeniden
//  kullanılabilir görünümler. Tüm ekranlar tutarlı geri bildirim sunar.
//

import SwiftUI

/// Genel amaçlı yükleniyor göstergesi.
struct LoadingStateView: View {
    var message: String = "Yükleniyor…"

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            ProgressView()
                .controlSize(.large)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .combine)
    }
}

/// Hata durumunu ve yeniden deneme seçeneğini gösteren görünüm.
struct ErrorStateView: View {
    let error: NetworkError
    var retryAction: (() -> Void)?

    var body: some View {
        ContentUnavailableView {
            Label(errorTitle, systemImage: error.systemImageName)
        } description: {
            Text(error.errorDescription ?? "Bir hata oluştu.")
        } actions: {
            if error.isRetryable, let retryAction {
                Button(action: retryAction) {
                    Label("Yeniden Dene", systemImage: "arrow.clockwise")
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }

    private var errorTitle: String {
        switch error {
        case .notConnected: "Bağlantı Yok"
        case .timedOut: "Zaman Aşımı"
        case .serverError: "Sunucu Hatası"
        default: "Bir Sorun Oluştu"
        }
    }
}

/// Sonuç bulunamadığında gösterilen boş durum görünümü.
struct EmptyStateView: View {
    let title: String
    let message: String
    var systemImage: String = "magnifyingglass"

    var body: some View {
        ContentUnavailableView {
            Label(title, systemImage: systemImage)
        } description: {
            Text(message)
        }
    }
}

#Preview("Hata") {
    ErrorStateView(error: .notConnected, retryAction: {})
}

#Preview("Boş") {
    EmptyStateView(title: "Sonuç Yok", message: "Aramanızla eşleşen hat bulunamadı.")
}
