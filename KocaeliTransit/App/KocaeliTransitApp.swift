//
//  KocaeliTransitApp.swift
//  KocaeliTransit
//
//  Uygulamanın giriş noktası. SwiftData kapsayıcısını, paylaşılan bağımlılıkları
//  ve tema/erişilebilirlik ayarlarını kurar.
//

import SwiftUI
import SwiftData

@main
struct KocaeliTransitApp: App {

    /// Uygulamanın paylaşılan bağımlılık kapsayıcısı.
    @State private var environment = AppEnvironment()

    /// Favori ve son arama modellerini içeren SwiftData kapsayıcısı.
    private let modelContainer: ModelContainer

    init() {
        do {
            let schema = Schema([FavoriteLine.self, RecentSearch.self])
            let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            self.modelContainer = try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            // Kalıcı depo açılamazsa uygulama yine çalışabilsin diye
            // bellek içi bir kapsayıcıya düşülür.
            let schema = Schema([FavoriteLine.self, RecentSearch.self])
            let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            self.modelContainer = try! ModelContainer(for: schema, configurations: [configuration])
        }
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(environment)
                .preferredColorScheme(environment.settings.themePreference.colorScheme)
                .dynamicTypeSize(environment.settings.fontSizePreference.dynamicTypeSize)
                .tint(Theme.Colors.accent)
        }
        .modelContainer(modelContainer)
    }
}
