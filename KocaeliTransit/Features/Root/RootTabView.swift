//
//  RootTabView.swift
//  KocaeliTransit
//
//  Uygulamanın ana sekme çubuğu. iOS 18'in yeni `Tab` API'sini kullanır.
//

import SwiftUI

/// Uygulamanın kök sekme yapısı.
struct RootTabView: View {

    @Environment(AppEnvironment.self) private var environment

    var body: some View {
        TabView {
            Tab("Hatlar", systemImage: "list.bullet") {
                HomeView()
            }

            Tab("Favoriler", systemImage: "star.fill") {
                FavoritesView()
            }

            Tab("Yakınım", systemImage: "location.fill") {
                NearbyStopsView()
            }

            Tab("Ayarlar", systemImage: "gearshape.fill") {
                SettingsView()
            }
        }
        .overlay(alignment: .top) {
            if !environment.networkMonitor.isConnected {
                OfflineBanner()
            }
        }
    }
}

/// İnternet bağlantısı yokken üstte beliren bilgilendirme şeridi.
private struct OfflineBanner: View {
    var body: some View {
        Label("Çevrimdışı — önbellekteki veriler gösteriliyor", systemImage: "wifi.slash")
            .font(.caption.weight(.medium))
            .foregroundStyle(.white)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(maxWidth: .infinity)
            .background(.orange, in: Capsule())
            .padding(.horizontal, Theme.Spacing.lg)
            .transition(.move(edge: .top).combined(with: .opacity))
            .accessibilityAddTraits(.isStaticText)
    }
}

#Preview {
    RootTabView()
        .environment(AppEnvironment())
        .modelContainer(for: [FavoriteLine.self, RecentSearch.self], inMemory: true)
}
