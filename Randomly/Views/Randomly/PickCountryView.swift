//
//  PickCountryView.swift
//  Random
//
//  Created by シンジャスティン on 2026/02/05.
//

import SwiftUI

struct PickCountryView: View {

    @State var selectedCountry: Country?
    @State private var history: [ResultHistoryItem] = []

    var copyText: String {
        guard let country = selectedCountry else { return "" }
        return """
        \(country.name)
        ISO: \(country.isoCode)
        Country Code: \(country.countryCode)
        Time Zone: \(country.timeZone)
        """
    }

    var body: some View {
        VStack(alignment: .center, spacing: 8.0) {
            Spacer()
            if let country = selectedCountry {
                VStack(spacing: 24.0) {
                    Text(country.name)
                        .font(.system(size: 50.0, weight: .heavy, design: .rounded))
                        .lineLimit(1)
                        .minimumScaleFactor(0.01)
                        .textSelection(.enabled)
                        .multilineTextAlignment(.center)
                        .transition(.scale.combined(with: .opacity))
                        .id(country.id)

                    VStack(spacing: 12.0) {
                        InfoRow(label: "Generate.Country.ISOCode", value: country.isoCode)
                        InfoRow(label: "Generate.Country.CountryCode", value: country.countryCode)
                        InfoRow(label: "Generate.Country.TimeZone", value: country.timeZone)
                    }
                    .font(.system(size: 18.0, design: .rounded))
                    .padding(.horizontal)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .tapToCopy(copyText)
            } else {
                Text("Generate.Country.Placeholder")
                    .font(.system(size: 40.0, weight: .medium, design: .rounded))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding()
                    .frame(maxWidth: .infinity)
            }
            Spacer()
        }
        .randomlyNavigation(title: "Generate.Country.ViewTitle")
        .resultHistory($history) { item in
            if let country = Country.allCountries.first(where: { $0.name == item.displayText }) {
                animateChange {
                    selectedCountry = country
                }
            }
        }
        .task {
            regenerate()
        }
        .actionBar(
            text: "Shared.Pick",
            icon: "sparkles",
            action: regenerate,
            disabled: .constant(false),
            copyValue: .constant(copyText),
            copyDisabled: .constant(selectedCountry == nil)
        )
    }

    func regenerate() {
        animateChange {
            selectedCountry = Country.allCountries.randomElement()
        }
        if let country = selectedCountry {
            history.record(copyText, displayText: country.name)
        }
    }
}

struct InfoRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(NSLocalizedString(label, comment: ""))
                .font(.headline)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(.body)
                .fontWeight(.semibold)
                .textSelection(.enabled)
        }
        .padding(.horizontal, 16.0)
    }
}
