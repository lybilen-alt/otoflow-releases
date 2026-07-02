//
//  HomeView.swift
//  KocaeliTransit
//
//  Ana sayfa. Tüm hatları kart görünümünde listeler; arama, filtreleme ve
//  sıralama sunar. Performans için `LazyVStack` ve tembel yükleme kullanır.
//

import SwiftUI
import SwiftData

struct HomeView: View {

    @Environment(AppEnvironment.self) private var environment
    @Environment(\.modelContext) private var modelContext

    /// Favori kimliklerini hızlı arama için canlı olarak izler.
    @Query private var favorites: [FavoriteLine]

    /// Son aramaları arama önerisi olarak sunmak için izler.
    @Query(sort: [SortDescriptor(\RecentSearch.searchedAt, order: .reverse)])
    private var recentSearches: [RecentSearch]

    @State private var viewModel: HomeViewModel?

    var body: some View {
        NavigationStack {
            Group {
                if let viewModel {
                    content(viewModel)
                } else {
                    LoadingStateView()
                }
            }
            .navigationTitle("Kocaeli Ulaşım")
            .toolbar { sortMenu }
        }
        .task {
            // Görünüm modeli, ortam hazır olduğunda bir kez oluşturulur.
            if viewModel == nil {
                viewModel = HomeViewModel(repository: environment.repository)
            }
            await viewModel?.loadLines(
                forceRefresh: environment.settings.autoRefreshEnabled
            )
        }
    }

    // MARK: - İçerik

    @ViewBuilder
    private func content(_ viewModel: HomeViewModel) -> some View {
        switch viewModel.state {
        case .idle, .loading:
            LoadingStateView(message: "Hatlar yükleniyor…")

        case .failed(let error):
            ErrorStateView(error: error) {
                Task { await viewModel.loadLines(forceRefresh: true) }
            }

        case .loaded:
            loadedContent(viewModel)
        }
    }

    @ViewBuilder
    private func loadedContent(_ viewModel: HomeViewModel) -> some View {
        let bindableModel = Bindable(viewModel)
        ScrollView {
            LazyVStack(spacing: Theme.Spacing.md) {
                if !viewModel.availableTypes.isEmpty {
                    TypeFilterBar(
                        types: viewModel.availableTypes,
                        selectedType: bindableModel.selectedType
                    )
                    .padding(.bottom, Theme.Spacing.xs)
                }

                if viewModel.displayedLines.isEmpty {
                    emptyResults(viewModel)
                } else {
                    ForEach(viewModel.displayedLines) { line in
                        NavigationLink(value: line) {
                            BusLineCard(
                                line: line,
                                isFavorite: favoriteIDs.contains(line.id),
                                onToggleFavorite: { toggleFavorite(line) }
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, Theme.Spacing.lg)
                }
            }
            .padding(.vertical, Theme.Spacing.md)
        }
        .background(Color(.systemGroupedBackground))
        .searchable(
            text: bindableModel.searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Hat no, isim veya durak ara"
        )
        .searchSuggestions {
            if viewModel.searchText.isEmpty && !recentSearches.isEmpty {
                Section("Son Aramalar") {
                    ForEach(recentSearches.prefix(6)) { search in
                        Label(search.term, systemImage: "clock.arrow.circlepath")
                            .searchCompletion(search.term)
                    }
                }
            }
        }
        .onSubmit(of: .search) { recordSearch(viewModel.searchText) }
        .refreshable { await viewModel.refresh() }
        .navigationDestination(for: BusLine.self) { line in
            LineDetailView(line: line)
        }
    }

    @ViewBuilder
    private func emptyResults(_ viewModel: HomeViewModel) -> some View {
        VStack(spacing: Theme.Spacing.lg) {
            EmptyStateView(
                title: "Sonuç Bulunamadı",
                message: "Aramanıza veya filtrenize uyan hat yok. Farklı bir terim deneyin."
            )
            if viewModel.isFiltering {
                Button("Filtreleri Temizle") {
                    withAnimation { viewModel.clearFilters() }
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(.top, Theme.Spacing.xxl)
    }

    // MARK: - Araç çubuğu

    @ToolbarContentBuilder
    private var sortMenu: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            if let viewModel {
                let bindable = Bindable(viewModel)
                Menu {
                    Picker("Sıralama", selection: bindable.sortOrder) {
                        ForEach(LineSortOrder.allCases) { order in
                            Text(order.displayName).tag(order)
                        }
                    }
                } label: {
                    Image(systemName: "arrow.up.arrow.down")
                }
                .accessibilityLabel("Sıralama seçenekleri")
            }
        }
    }

    // MARK: - Favoriler

    private var favoriteIDs: Set<String> {
        Set(favorites.map(\.lineID))
    }

    private func toggleFavorite(_ line: BusLine) {
        let service = FavoritesService(modelContext: modelContext)
        withAnimation(.snappy) {
            service.toggle(line)
        }
    }

    private func recordSearch(_ term: String) {
        let service = RecentSearchService(modelContext: modelContext)
        service.record(term: term)
    }
}

#Preview {
    HomeView()
        .environment(AppEnvironment())
        .modelContainer(for: [FavoriteLine.self, RecentSearch.self], inMemory: true)
}
