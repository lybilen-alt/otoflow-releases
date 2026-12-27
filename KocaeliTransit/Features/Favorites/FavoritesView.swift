//
//  FavoritesView.swift
//  KocaeliTransit
//
//  Favori hatların listesi. Düzenleme (silme, sıralama) ve tek dokunuşla
//  detaya erişim sunar.
//

import SwiftUI
import SwiftData

struct FavoritesView: View {

    @Environment(AppEnvironment.self) private var environment
    @Environment(\.modelContext) private var modelContext

    @Query(sort: [SortDescriptor(\FavoriteLine.sortOrder, order: .forward)])
    private var favorites: [FavoriteLine]

    @State private var viewModel: FavoritesViewModel?
    @State private var editMode: EditMode = .inactive

    var body: some View {
        NavigationStack {
            Group {
                if favorites.isEmpty {
                    emptyState
                } else {
                    favoritesList
                }
            }
            .navigationTitle("Favoriler")
            .toolbar {
                if !favorites.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        EditButton()
                    }
                }
            }
            .navigationDestination(for: BusLine.self) { line in
                LineDetailView(line: line)
            }
            .environment(\.editMode, $editMode)
        }
        .task {
            if viewModel == nil {
                viewModel = FavoritesViewModel(repository: environment.repository)
            }
            await viewModel?.loadLines()
        }
    }

    // MARK: - Liste

    private var favoritesList: some View {
        List {
            ForEach(favorites) { favorite in
                row(for: favorite)
            }
            .onDelete(perform: delete)
            .onMove(perform: move)
        }
        .listStyle(.insetGrouped)
    }

    @ViewBuilder
    private func row(for favorite: FavoriteLine) -> some View {
        if let line = viewModel?.line(for: favorite) {
            NavigationLink(value: line) {
                FavoriteRow(favorite: favorite)
            }
        } else {
            // Tam veri henüz yüklenmediyse yine de gösterilebilir bilgi.
            FavoriteRow(favorite: favorite)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Boş durum

    private var emptyState: some View {
        ContentUnavailableView {
            Label("Henüz Favori Yok", systemImage: "star")
        } description: {
            Text("Hatları favorilere ekleyerek buradan hızlıca erişebilirsiniz. Bir hattın yanındaki yıldıza dokunun.")
        }
    }

    // MARK: - Düzenleme işlemleri

    private func delete(at offsets: IndexSet) {
        let service = FavoritesService(modelContext: modelContext)
        for index in offsets {
            service.remove(lineID: favorites[index].lineID)
        }
    }

    private func move(from source: IndexSet, to destination: Int) {
        var reordered = favorites
        reordered.move(fromOffsets: source, toOffset: destination)
        let service = FavoritesService(modelContext: modelContext)
        service.reorder(reordered)
    }
}

/// Favori listesindeki tek satır.
private struct FavoriteRow: View {
    let favorite: FavoriteLine

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            LineBadge(number: favorite.lineNumber, type: favorite.transitType, size: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text(favorite.lineName)
                    .font(.headline)
                    .lineLimit(1)
                Text(favorite.transitType.displayName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, Theme.Spacing.xs)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    FavoritesView()
        .environment(AppEnvironment())
        .modelContainer(for: [FavoriteLine.self, RecentSearch.self], inMemory: true)
}
