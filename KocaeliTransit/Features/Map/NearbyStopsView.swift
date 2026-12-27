//
//  NearbyStopsView.swift
//  KocaeliTransit
//
//  Kullanıcının konumuna göre yakın durakları harita ve liste olarak gösteren
//  ekran. Seçilen durağa Apple Maps ile rota oluşturulabilir.
//

import SwiftUI
import MapKit

struct NearbyStopsView: View {

    @Environment(AppEnvironment.self) private var environment
    @State private var viewModel: NearbyStopsViewModel?
    @State private var cameraPosition: MapCameraPosition = .automatic
    @State private var selectedStop: Stop?

    private var locationManager: LocationManager { environment.locationManager }

    var body: some View {
        NavigationStack {
            Group {
                if let viewModel {
                    content(viewModel)
                } else {
                    LoadingStateView()
                }
            }
            .navigationTitle("Yakınımdaki Duraklar")
            .navigationBarTitleDisplayMode(.inline)
        }
        .task {
            if viewModel == nil {
                viewModel = NearbyStopsViewModel(
                    repository: environment.repository,
                    locationManager: locationManager
                )
            }
            locationManager.requestPermission()
            await viewModel?.loadStops()
        }
    }

    @ViewBuilder
    private func content(_ viewModel: NearbyStopsViewModel) -> some View {
        if !locationManager.isAuthorized {
            permissionPrompt
        } else {
            VStack(spacing: 0) {
                map(viewModel)
                    .frame(height: 260)
                nearbyList(viewModel)
            }
        }
    }

    // MARK: - Harita

    private func map(_ viewModel: NearbyStopsViewModel) -> some View {
        Map(position: $cameraPosition, selection: $selectedStop) {
            UserAnnotation()
            ForEach(viewModel.allStops) { stop in
                if let coordinate = stop.coordinate {
                    Marker(stop.name, systemImage: "bus.fill", coordinate: coordinate)
                        .tint(.green)
                        .tag(stop)
                }
            }
        }
        .mapControls {
            MapUserLocationButton()
            MapCompass()
        }
        .onChange(of: locationManager.currentLocation) { _, newValue in
            if let location = newValue {
                cameraPosition = .region(
                    MKCoordinateRegion(
                        center: location.coordinate,
                        latitudinalMeters: 2000,
                        longitudinalMeters: 2000
                    )
                )
            }
        }
    }

    // MARK: - Liste

    @ViewBuilder
    private func nearbyList(_ viewModel: NearbyStopsViewModel) -> some View {
        let stops = viewModel.nearestStops()
        if locationManager.currentLocation == nil {
            LoadingStateView(message: "Konumunuz alınıyor…")
        } else if stops.isEmpty {
            EmptyStateView(
                title: "Yakında Durak Yok",
                message: "Bulunduğunuz bölgede kayıtlı durak bulunamadı.",
                systemImage: "mappin.slash"
            )
        } else {
            List(stops) { nearby in
                NearbyStopRow(nearby: nearby) {
                    openInMaps(nearby.stop)
                }
            }
            .listStyle(.plain)
        }
    }

    // MARK: - İzin istemi

    private var permissionPrompt: some View {
        ContentUnavailableView {
            Label("Konum İzni Gerekli", systemImage: "location.slash")
        } description: {
            Text("Yakınınızdaki durakları gösterebilmemiz için konum iznine ihtiyacımız var.")
        } actions: {
            Button("Konuma İzin Ver") {
                locationManager.requestPermission()
            }
            .buttonStyle(.borderedProminent)

            if let error = locationManager.locationError {
                Text(error)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }

    /// Seçilen durağa Apple Maps ile yürüme rotası açar.
    private func openInMaps(_ stop: Stop) {
        guard let coordinate = stop.coordinate else { return }
        let placemark = MKPlacemark(coordinate: coordinate)
        let mapItem = MKMapItem(placemark: placemark)
        mapItem.name = stop.name
        mapItem.openInMaps(launchOptions: [
            MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeWalking
        ])
    }
}

/// Yakın durak listesindeki tek satır.
private struct NearbyStopRow: View {
    let nearby: NearbyStop
    let onRoute: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: "bus.fill")
                .foregroundStyle(.green)
                .frame(width: 32, height: 32)
                .background(.green.opacity(0.15), in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(nearby.stop.name)
                    .font(.headline)
                Text(nearby.distance.formattedDistance + " • " + nearby.lineNumbers.prefix(6).joined(separator: ", ") + " nolu hatlar")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)

            Button(action: onRoute) {
                Image(systemName: "figure.walk.circle.fill")
                    .font(.title2)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(nearby.stop.name) durağına yürüyüş rotası")
        }
        .padding(.vertical, Theme.Spacing.xs)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    NearbyStopsView()
        .environment(AppEnvironment())
}
