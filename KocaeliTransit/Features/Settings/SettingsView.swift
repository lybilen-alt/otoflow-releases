//
//  SettingsView.swift
//  KocaeliTransit
//
//  Uygulama ayarları: tema, yazı tipi boyutu, bildirimler, veri yenileme ve
//  son aramaların yönetimi.
//

import SwiftUI
import SwiftData

struct SettingsView: View {

    @Environment(AppEnvironment.self) private var environment
    @Environment(\.modelContext) private var modelContext

    @Query(sort: [SortDescriptor(\RecentSearch.searchedAt, order: .reverse)])
    private var recentSearches: [RecentSearch]

    @State private var showClearCacheAlert = false
    @State private var cacheCleared = false

    private var settings: AppSettings { environment.settings }

    var body: some View {
        NavigationStack {
            Form {
                appearanceSection
                dataSection
                recentSearchesSection
                aboutSection
            }
            .navigationTitle("Ayarlar")
        }
    }

    // MARK: - Görünüm

    private var appearanceSection: some View {
        Section("Görünüm") {
            let bindable = Bindable(settings)

            Picker("Tema", selection: bindable.themePreference) {
                ForEach(ThemePreference.allCases) { theme in
                    Text(theme.displayName).tag(theme)
                }
            }

            Picker("Yazı Tipi Boyutu", selection: bindable.fontSizePreference) {
                ForEach(FontSizePreference.allCases) { size in
                    Text(size.displayName).tag(size)
                }
            }
        }
    }

    // MARK: - Veri

    private var dataSection: some View {
        Section {
            let bindable = Bindable(settings)

            Toggle("Bildirimler", isOn: bindable.notificationsEnabled)
            Toggle("Açılışta Otomatik Yenile", isOn: bindable.autoRefreshEnabled)

            Button(role: .destructive) {
                showClearCacheAlert = true
            } label: {
                Label("Önbelleği Temizle", systemImage: "trash")
            }
        } header: {
            Text("Veri")
        } footer: {
            Text("Otomatik yenileme açıkken uygulama her açıldığında güncel hat verileri indirilir.")
        }
        .alert("Önbellek Temizlensin mi?", isPresented: $showClearCacheAlert) {
            Button("İptal", role: .cancel) {}
            Button("Temizle", role: .destructive) { clearCache() }
        } message: {
            Text("İndirilen hat verileri silinecek ve bir sonraki açılışta yeniden indirilecek.")
        }
        .overlay(alignment: .bottom) {
            if cacheCleared {
                Label("Önbellek temizlendi", systemImage: "checkmark.circle.fill")
                    .font(.footnote)
                    .padding(Theme.Spacing.sm)
                    .background(.ultraThinMaterial, in: Capsule())
                    .transition(.opacity)
            }
        }
    }

    // MARK: - Son aramalar

    @ViewBuilder
    private var recentSearchesSection: some View {
        if !recentSearches.isEmpty {
            Section {
                ForEach(recentSearches) { search in
                    HStack {
                        Image(systemName: "clock.arrow.circlepath")
                            .foregroundStyle(.secondary)
                        Text(search.term)
                    }
                }
                .onDelete(perform: deleteRecent)

                Button(role: .destructive) {
                    clearRecentSearches()
                } label: {
                    Text("Tüm Aramaları Sil")
                }
            } header: {
                Text("Son Aramalar")
            }
        }
    }

    // MARK: - Hakkında

    private var aboutSection: some View {
        Section("Hakkında") {
            LabeledContent("Sürüm", value: appVersion)
            LabeledContent("Veri Kaynağı", value: "Kocaeli B.B.")
            Link(destination: URL(string: "https://www.kocaeli.bel.tr/hatlar/")!) {
                Label("Resmi Hatlar Sayfası", systemImage: "safari")
            }
        }
    }

    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }

    // MARK: - Eylemler

    private func clearCache() {
        CacheService().clear()
        withAnimation { cacheCleared = true }
        Task {
            try? await Task.sleep(for: .seconds(2))
            withAnimation { cacheCleared = false }
        }
    }

    private func deleteRecent(at offsets: IndexSet) {
        let service = RecentSearchService(modelContext: modelContext)
        for index in offsets {
            service.delete(recentSearches[index])
        }
    }

    private func clearRecentSearches() {
        let service = RecentSearchService(modelContext: modelContext)
        service.clearAll()
    }
}

#Preview {
    SettingsView()
        .environment(AppEnvironment())
        .modelContainer(for: [FavoriteLine.self, RecentSearch.self], inMemory: true)
}
