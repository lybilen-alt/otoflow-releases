//
//  LineDetailView.swift
//  KocaeliTransit
//
//  Bir hattın tüm ayrıntılarını gösteren ekran: hat bilgisi, yön seçimi,
//  harita, durak listesi ve sefer saatleri. Erişilebilirlik ve Dynamic Type
//  desteği tam olarak sağlanır.
//

import SwiftUI
import SwiftData

struct LineDetailView: View {

    let line: BusLine

    @Environment(AppEnvironment.self) private var environment
    @Environment(\.modelContext) private var modelContext
    @Query private var favorites: [FavoriteLine]

    @State private var viewModel: LineDetailViewModel?
    @State private var showsFullMap = false

    private var color: Color { Theme.Colors.color(for: line.type) }

    var body: some View {
        Group {
            if let viewModel {
                content(viewModel)
            } else {
                LoadingStateView()
            }
        }
        .navigationTitle("Hat \(line.number)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { favoriteButton }
        .task {
            if viewModel == nil {
                viewModel = LineDetailViewModel(line: line, repository: environment.repository)
            }
            recordRecentView()
            await viewModel?.refreshDetail()
        }
    }

    // MARK: - İçerik

    @ViewBuilder
    private func content(_ viewModel: LineDetailViewModel) -> some View {
        let bindable = Bindable(viewModel)
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                header
                infoRow
                directionPicker(bindable)

                if let direction = viewModel.selectedDirection {
                    mapSection(direction)
                    stopsSection(direction)
                    scheduleSection(viewModel, bindable)
                }

                sourceLink
            }
            .padding(Theme.Spacing.lg)
        }
        .background(Color(.systemGroupedBackground))
        .fullScreenCover(isPresented: $showsFullMap) {
            if let direction = viewModel.selectedDirection {
                NavigationStack {
                    RouteMapView(direction: direction, color: color)
                        .ignoresSafeArea(edges: .bottom)
                        .navigationTitle(direction.title)
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .topBarTrailing) {
                                Button("Kapat") { showsFullMap = false }
                            }
                        }
                }
            }
        }
    }

    // MARK: - Bölümler

    private var header: some View {
        HStack(spacing: Theme.Spacing.md) {
            LineBadge(number: line.number, type: line.type, size: 64)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(line.name)
                    .font(.title3.weight(.bold))
                Text(line.type.displayName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
    }

    private var infoRow: some View {
        HStack(spacing: Theme.Spacing.md) {
            infoTile("mappin.and.ellipse", "\(line.allStops.count)", "Durak")
            if let duration = line.estimatedDurationMinutes {
                infoTile("clock", "\(duration) dk", "Süre")
            }
            if let length = line.lengthKilometers {
                infoTile("ruler", String(format: "%.1f", length), "km")
            }
        }
    }

    private func infoTile(_ symbol: String, _ value: String, _ label: String) -> some View {
        VStack(spacing: Theme.Spacing.xs) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(color)
            Text(value)
                .font(.headline)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(value) \(label)")
    }

    @ViewBuilder
    private func directionPicker(_ bindable: Bindable<LineDetailViewModel>) -> some View {
        if line.directions.count > 1 {
            Picker("Yön", selection: bindable.selectedDirectionID) {
                ForEach(line.directions) { direction in
                    Text(direction.kind.displayName).tag(direction.id)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    private func mapSection(_ direction: RouteDirection) -> some View {
        SectionCard(title: "Güzergâh Haritası", systemImage: "map") {
            RouteMapView(direction: direction, color: color)
                .frame(height: 220)
                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous))
                .overlay(alignment: .topTrailing) {
                    Button {
                        showsFullMap = true
                    } label: {
                        Image(systemName: "arrow.up.left.and.arrow.down.right")
                            .padding(Theme.Spacing.sm)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    .padding(Theme.Spacing.sm)
                    .accessibilityLabel("Haritayı tam ekran aç")
                }
        }
    }

    private func stopsSection(_ direction: RouteDirection) -> some View {
        SectionCard(title: "Duraklar (\(direction.stops.count))", systemImage: "list.bullet") {
            StopListView(stops: direction.stops, color: color)
        }
    }

    private func scheduleSection(
        _ viewModel: LineDetailViewModel,
        _ bindable: Bindable<LineDetailViewModel>
    ) -> some View {
        SectionCard(title: "Sefer Saatleri", systemImage: "clock") {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                if let next = viewModel.nextDeparture {
                    Label("Sıradaki sefer: \(next)", systemImage: "arrow.right.circle.fill")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(color)
                }
                Picker("Gün", selection: bindable.selectedDayType) {
                    ForEach(DayType.allCases) { day in
                        Text(day.displayName).tag(day)
                    }
                }
                .pickerStyle(.segmented)

                ScheduleView(
                    departures: viewModel.departures,
                    nextDeparture: viewModel.nextDeparture,
                    color: color
                )
            }
        }
    }

    @ViewBuilder
    private var sourceLink: some View {
        if let url = line.sourceURL {
            Link(destination: url) {
                Label("Resmi sayfada görüntüle", systemImage: "safari")
                    .font(.subheadline)
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.top, Theme.Spacing.sm)
        }
    }

    // MARK: - Araç çubuğu

    @ToolbarContentBuilder
    private var favoriteButton: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                toggleFavorite()
            } label: {
                Image(systemName: isFavorite ? "star.fill" : "star")
                    .foregroundStyle(isFavorite ? .yellow : .primary)
                    .contentTransition(.symbolEffect(.replace))
            }
            .accessibilityLabel(isFavorite ? "Favorilerden çıkar" : "Favorilere ekle")
        }
    }

    // MARK: - Favori & geçmiş

    private var isFavorite: Bool {
        favorites.contains { $0.lineID == line.id }
    }

    private func toggleFavorite() {
        let service = FavoritesService(modelContext: modelContext)
        withAnimation(.snappy) { service.toggle(line) }
    }

    private func recordRecentView() {
        let service = RecentSearchService(modelContext: modelContext)
        service.record(term: line.number, lineID: line.id)
    }
}

/// Başlıklı, kart yüzeyli bir içerik bölümü.
struct SectionCard<Content: View>: View {
    let title: String
    let systemImage: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Label(title, systemImage: systemImage)
                .font(.headline)
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.lg)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.lg, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }
}

#Preview {
    NavigationStack {
        LineDetailView(line: SampleData.line1)
    }
    .environment(AppEnvironment())
    .modelContainer(for: [FavoriteLine.self, RecentSearch.self], inMemory: true)
}
