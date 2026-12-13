//
//  ShuffleLettersView.swift
//  Random
//
//  Created by Claude on 2026/03/31.
//

import SwiftUI

struct ShuffleLettersView: View {

    @State var inputText: String = ""
    @State var result: String = ""
    @FocusState var isTextFieldActive: Bool
    @State private var history: [ResultHistoryItem] = []

    var body: some View {
        LargeDisplayTextView(result, fontSize: 80)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .randomlyNavigation(title: "Shuffle.Letters.ViewTitle")
            .resultHistory($history) { item in
                animateChange {
                    result = item.value
                }
            }
            .toolBottomSheet(
                text: "Shared.Shuffle",
                icon: "arrow.up.and.down.and.sparkles",
                action: shuffle,
                disabled: inputText.isEmpty,
                copyValue: result,
                copyDisabled: result.isEmpty
            ) {
                HStack(spacing: 8) {
                    TextField("Shuffle.Letters.Placeholder", text: $inputText)
                        .submitLabel(.done)
                        .focused($isTextFieldActive)
                        .onSubmit {
                            isTextFieldActive = false
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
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

    func shuffle() {
        animateChange {
            result = String(inputText.shuffled())
        }
        history.record(result)
    }
}
