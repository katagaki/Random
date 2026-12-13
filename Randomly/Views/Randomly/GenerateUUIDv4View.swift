//
//  GenerateUUIDv4View.swift
//  Random
//
//  Created by Claude on 2026/04/01.
//

import SwiftUI

struct GenerateUUIDv4View: View {

    @State var generatedUUID: String = ""
    @State private var history: [ResultHistoryItem] = []

    var body: some View {
        VStack(alignment: .center, spacing: 8.0) {
            Spacer()
            ScrollView(.horizontal) {
                Text(generatedUUID)
                    .font(.system(size: 30, weight: .heavy, design: .monospaced))
                    .lineLimit(1)
                    .textSelection(.enabled)
                    .padding()
                    .contentTransition(.numericText())
            }
            .scrollIndicators(.hidden)
            .tapToCopy(generatedUUID)
            Spacer()
        }
        .task {
            regenerate()
        }
        .randomlyNavigation(title: "Generate.UUIDv4.ViewTitle")
        .resultHistory($history) { item in
            animateChange {
                generatedUUID = item.value
            }
        }
        .actionBar(
            text: "Shared.Generate",
            icon: "sparkles",
            action: regenerate,
            disabled: .constant(false),
            copyValue: .constant(generatedUUID)
        )
    }

    func regenerate() {
        animateChange {
            generatedUUID = UUID().uuidString
        }
        history.record(generatedUUID)
    }
}
