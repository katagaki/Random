//
//  GenerateCoordinateView.swift
//  Random
//
//  Created by シンジャスティン on 2026/02/06.
//

import SwiftUI
import MapKit
import CoreLocation

struct GenerateCoordinateView: View {

    @State var latitude: Double = 0.0
    @State var longitude: Double = 0.0
    @State var position: MapCameraPosition = .automatic
    @FocusState var isTextFieldActive: Bool
    @State private var history: [ResultHistoryItem] = []
    @State private var historyCoordinates: [String: (Double, Double)] = [:]
    @State private var placeName: String?
    @State private var isGeocoding: Bool = false
    @State private var geocodeTask: Task<Void, Never>?

    var copyText: String {
        "\(String(format: "%.6f", latitude)), \(String(format: "%.6f", longitude))"
    }

    var body: some View {
        Map(position: $position) {
            Marker("", coordinate: CLLocationCoordinate2D(latitude: latitude, longitude: longitude))
        }
        .ignoresSafeArea(edges: .bottom)
        .transition(.opacity)
        .task {
            regenerate()
        }
        .onDisappear {
            geocodeTask?.cancel()
        }
        .navigationTitle("Generate.Coordinate.ViewTitle")
        .navigationBarTitleDisplayMode(.inline)
        .resultHistory($history) { item in
            if let coord = historyCoordinates[item.value] {
                withAnimation(.default.speed(2)) {
                    latitude = coord.0
                    longitude = coord.1
                    position = .camera(MapCamera(
                        centerCoordinate: CLLocationCoordinate2D(latitude: latitude, longitude: longitude),
                        distance: 10000000
                    ))
                }
                reverseGeocode(latitude: coord.0, longitude: coord.1)
            }
        }
        .toolBottomSheet(
            text: "Shared.Generate",
            icon: "sparkles",
            action: regenerate,
            copyValue: copyText
        ) {
            HStack(spacing: 8) {
                if isGeocoding {
                    ProgressView()
                        .controlSize(.small)
                } else {
                    Image(systemName: placeName != nil ? "mappin.and.ellipse" : "water.waves")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                }

                Group {
                    if let placeName {
                        Text(placeName)
                            .foregroundStyle(.primary)
                    } else if isGeocoding {
                        Text("Generate.Coordinate.Locating")
                            .foregroundStyle(.secondary)
                    } else {
                        Text("Generate.Coordinate.UnknownPlace")
                            .foregroundStyle(.secondary)
                    }
                }
                .font(.subheadline.weight(.medium))
                .lineLimit(1)
                .truncationMode(.tail)

                Spacer(minLength: 4)

                Button(action: openInMaps) {
                    Label("Generate.Coordinate.OpenInMaps", systemImage: "map")
                        .font(.caption.weight(.semibold))
                        .lineLimit(1)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.accentColor.opacity(0.14), in: Capsule())
                        .foregroundStyle(Color.accentColor)
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 10) {
                coordinateReadout("Shared.Latitude", value: latitude)
                coordinateReadout("Shared.Longitude", value: longitude)
            }
        }
    }

    private func openInMaps() {
        let location = CLLocation(latitude: latitude, longitude: longitude)
        let mapItem = MKMapItem(location: location, address: nil)
        mapItem.name = placeName ?? copyText
        mapItem.openInMaps()
    }

    private func reverseGeocode(latitude: Double, longitude: Double) {
        geocodeTask?.cancel()
        placeName = nil
        isGeocoding = true
        geocodeTask = Task {
            let location = CLLocation(latitude: latitude, longitude: longitude)
            guard let request = MKReverseGeocodingRequest(location: location) else {
                isGeocoding = false
                return
            }
            do {
                let mapItems = try await request.mapItems
                guard !Task.isCancelled else { return }
                if let item = mapItems.first {
                    let reps = item.addressRepresentations
                    let resolved = reps?.cityWithContext(.full)
                        ?? reps?.regionName
                        ?? item.name
                    if let resolved, !resolved.isEmpty {
                        placeName = resolved
                    }
                }
            } catch {
                // Keep nil to show ocean/uninhabited fallback
            }
            if !Task.isCancelled {
                isGeocoding = false
            }
        }
    }

    private func coordinateReadout(_ title: LocalizedStringKey, value: Double) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
            Text(String(format: "%.5f", value))
                .font(.subheadline.weight(.semibold).monospacedDigit())
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
    }

    func regenerate() {
        withAnimation(.default.speed(2)) {
            let landRegions: [(latRange: ClosedRange<Double>, lonRange: ClosedRange<Double>)] = [
                // North America
                (15...72, -168...(-52)),
                // South America
                (-56...13, -82...(-34)),
                // Europe
                (36...71, -10...40),
                // Africa
                (-35...37, -18...52),
                // Asia
                (-10...77, 26...180),
                // Australia/Oceania
                (-47...(-10), 113...180),
                // Additional Asia/Russia
                (40...77, -180...(-130))
            ]

            if Double.random(in: 0...1) < 0.8 {
                let region = landRegions.randomElement()!
                latitude = Double.random(in: region.latRange)
                longitude = Double.random(in: region.lonRange)
            } else {
                latitude = Double.random(in: -90...90)
                longitude = Double.random(in: -180...180)
            }

            position = .camera(MapCamera(
                centerCoordinate: CLLocationCoordinate2D(latitude: latitude, longitude: longitude),
                distance: 10000000
            ))
        }
        let text = copyText
        historyCoordinates[text] = (latitude, longitude)
        history.record(text)
        reverseGeocode(latitude: latitude, longitude: longitude)
    }
}
