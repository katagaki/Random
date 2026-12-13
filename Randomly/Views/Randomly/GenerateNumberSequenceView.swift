//
//  GenerateNumberSequenceView.swift
//  Random
//
//  Created by Claude on 2026/04/01.
//

import SwiftUI

struct GenerateNumberSequenceView: View {

    @State var numbers: [Int] = []
    @State var count: Float = 5
    @State var minimum: String = "1"
    @State var maximum: String = "100"
    @FocusState var isTextFieldActive: Bool
    @State private var history: [ResultHistoryItem] = []

    var sequenceText: String {
        numbers.map(String.init).joined(separator: ", ")
    }

    var body: some View {
        ScrollView(.vertical) {
            Text(sequenceText)
                .font(.system(size: numbers.count > 10 ? 28 : 36, weight: .heavy, design: .rounded))
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.5)
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
                .contentTransition(.numericText())
                .frame(maxWidth: .infinity)
                .containerRelativeFrame(.vertical)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .tapToCopy(sequenceText)
        .task {
            regenerate()
        }
        .randomlyNavigation(title: "Generate.NumberSequence.ViewTitle")
        .resultHistory($history) { item in
            let parsed = item.value
                .components(separatedBy: ", ")
                .compactMap(Int.init)
            if !parsed.isEmpty {
                animateChange {
                    numbers = parsed
                }
            }
        }
        .toolBottomSheet(
            text: "Shared.Generate",
            icon: "sparkles",
            action: regenerate,
            disabled: parsedMin > parsedMax,
            copyValue: sequenceText
        ) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Generate.NumberSequence.Count.\(String(Int(count)))")
                    .font(.subheadline.weight(.medium))
                Slider(value: $count, in: 1...20, step: 1)
            }
            HStack(spacing: 10) {
                Text("Shared.Min")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                TextField("1", text: $minimum)
                    .keyboardType(.numberPad)
                    .focused($isTextFieldActive)
                    .font(.body.weight(.semibold).monospacedDigit())
                    .multilineTextAlignment(.trailing)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
                Text("Shared.Max")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                TextField("100", text: $maximum)
                    .keyboardType(.numberPad)
                    .focused($isTextFieldActive)
                    .font(.body.weight(.semibold).monospacedDigit())
                    .multilineTextAlignment(.trailing)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
                if isTextFieldActive {
                    Button {
                        isTextFieldActive = false
                    } label: {
                        Image(systemName: "keyboard.chevron.compact.down")
                            .font(.body.weight(.semibold))
                            .padding(8)
                            .background(.primary.opacity(0.08), in: Circle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    var parsedMin: Int {
        Int(minimum) ?? 1
    }

    var parsedMax: Int {
        Int(maximum) ?? 100
    }

    func regenerate() {
        let min = parsedMin
        let max = parsedMax
        guard min <= max else { return }
        animateChange {
            numbers = (0..<Int(count)).map { _ in Int.random(in: min...max) }
        }
        history.record(sequenceText)
    }
}
