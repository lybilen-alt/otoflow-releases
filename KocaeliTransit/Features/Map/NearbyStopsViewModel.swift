//
//  NearbyStopsViewModel.swift
//  KocaeliTransit
//
//  Kullanıcının yakınındaki durakları hesaplayan görünüm modeli. Tüm hatların
//  duraklarını toplar, tekilleştirir ve konuma göre sıralar.
//

import Foundation
import CoreLocation
import Observation

/// Bir durağı ve o durağı kullanan hatları bir arada tutan görünüm modeli.
struct NearbyStop: Identifiable, Equatable {
    let stop: Stop
    let distance: CLLocationDistance
    let lineNumbers: [String]

    var id: String { stop.id }
}

@MainActor
@Observable
final class NearbyStopsViewModel {

    private let repository: TransitRepositoryProtocol
    private let locationManager: LocationManager

    /// Koordinatı olan tüm duraklar (tekilleştirilmiş) ve onları kullanan hatlar.
    private var stopIndex: [Stop: Set<String>] = [:]

    /// Yüklenme durumu.
    private(set) var isLoading = false

    init(repository: TransitRepositoryProtocol, locationManager: LocationManager) {
        self.repository = repository
        self.locationManager = locationManager
    }

    /// Tüm hatları yükleyip durak indeksini oluşturur.
    func loadStops() async {
        isLoading = true
        defer { isLoading = false }
        guard let lines = try? await repository.fetchLines() else { return }

        var index: [Stop: Set<String>] = [:]
        for line in lines {
            for stop in line.allStops where stop.hasCoordinate {
                index[stop, default: []].insert(line.number)
            }
        }
        stopIndex = index
    }

    /// Kullanıcıya en yakın durakları, onları kullanan hat numaralarıyla döndürür.
    func nearestStops(limit: Int = 15) -> [NearbyStop] {
        let stops = Array(stopIndex.keys)
        let nearest = locationManager.nearestStops(from: stops, limit: limit)
        return nearest.map { pair in
            let lineNumbers = (stopIndex[pair.stop] ?? []).sorted {
                (Int($0.filter(\.isNumber)) ?? .max) < (Int($1.filter(\.isNumber)) ?? .max)
            }
            return NearbyStop(stop: pair.stop, distance: pair.distance, lineNumbers: lineNumbers)
        }
    }

    /// Haritada gösterilecek tüm duraklar.
    var allStops: [Stop] {
        Array(stopIndex.keys)
    }
}
