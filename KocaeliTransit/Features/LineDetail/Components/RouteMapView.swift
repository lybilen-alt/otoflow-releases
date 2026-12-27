//
//  RouteMapView.swift
//  KocaeliTransit
//
//  Bir güzergâh yönünü Apple Maps üzerinde çizen bileşen. Durak pinlerini,
//  güzergâh çizgisini ve kullanıcının konumunu gösterir.
//

import SwiftUI
import MapKit

/// Seçili yönün güzergâhını harita üzerinde gösterir.
struct RouteMapView: View {
    let direction: RouteDirection
    let color: Color
    var showsUserLocation: Bool = true

    @State private var cameraPosition: MapCameraPosition = .automatic

    private var coordinates: [CLLocationCoordinate2D] {
        direction.polyline
    }

    var body: some View {
        Map(position: $cameraPosition) {
            if showsUserLocation {
                UserAnnotation()
            }

            if coordinates.count > 1 {
                MapPolyline(coordinates: coordinates)
                    .stroke(color, style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
            }

            ForEach(direction.stops) { stop in
                if let coordinate = stop.coordinate {
                    Marker(stop.name, systemImage: "bus", coordinate: coordinate)
                        .tint(color)
                }
            }
        }
        .mapControls {
            MapUserLocationButton()
            MapCompass()
        }
        .onAppear(perform: frameRoute)
        .onChange(of: direction.id) { frameRoute() }
        .accessibilityLabel("\(direction.title) güzergâh haritası")
    }

    /// Kamerayı tüm güzergâhı içine alacak biçimde ayarlar.
    private func frameRoute() {
        guard !coordinates.isEmpty else {
            cameraPosition = .automatic
            return
        }
        let rect = coordinates.reduce(MKMapRect.null) { partialResult, coordinate in
            let point = MKMapPoint(coordinate)
            let pointRect = MKMapRect(x: point.x, y: point.y, width: 0, height: 0)
            return partialResult.union(pointRect)
        }
        let padded = rect.insetBy(dx: -rect.size.width * 0.2 - 500, dy: -rect.size.height * 0.2 - 500)
        cameraPosition = .rect(padded)
    }
}

#Preview {
    RouteMapView(direction: SampleData.line1.outboundDirection!, color: .green)
        .frame(height: 300)
}
