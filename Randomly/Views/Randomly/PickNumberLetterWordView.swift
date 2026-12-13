//
//  PickNumberLetterWordView.swift
//  Random
//
//  Created by シンジャスティン on 2023/08/26.
//

import Combine
import SwiftUI

struct PickNumberLetterWordView: View {

    @State var mode: GenerateType
    @State var result: String = ""
    @State var rangeStart: Int = 1
    @State var rangeEnd: Int = 100
    @FocusState var isTextFieldActive: Bool
    @State private var history: [ResultHistoryItem] = []

    var isPickDisabled: Bool {
        rangeEnd <= rangeStart ||
        rangeStart < -99999999999999999 ||
        rangeEnd > 99999999999999999
    }

    var body: some View {
        LargeDisplayTextView(result, fontSize: 200)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .task {
                regenerate()
            }
            .randomlyNavigation(title: LocalizedStringKey(mode.rawValue))
            .resultHistory($history) { item in
                animateChange {
                    result = item.value
                }
            }
            .modifier(
                PickNumberBottomSheetModifier(
                    mode: mode,
                    rangeStart: $rangeStart,
                    rangeEnd: $rangeEnd,
                    isTextFieldActive: $isTextFieldActive,
                    isPickDisabled: isPickDisabled,
                    result: result,
                    action: regenerate
                )
            )
    }

    func regenerate() {
        animateChange {
            switch mode {
            case .number:
                result = String(Int.random(in: rangeStart...rangeEnd))
            case .letter:
                let letterIndex: Int = Int.random(in: 0...25)
                result = String(Character(UnicodeScalar(65 + letterIndex)!))
            }
        }
        history.record(result)
    }
}

// swiftlint:disable line_length
// Modified input length limiter from:
// https://sanzaru84.medium.com/swiftui-an-updated-approach-to-limit-the-amount-of-characters-in-a-textfield-view-984c942a156
// swiftlint:enable line_length

struct TextFieldLimitModifer: ViewModifier {
    @Binding var value: Int
    var length: Int

    func body(content: Content) -> some View {
        content
            .onReceive(Just(value)) {
                value = Int(String($0).prefix(length))!
            }
    }
}

private struct PickNumberBottomSheetModifier: ViewModifier {
    let mode: GenerateType
    @Binding var rangeStart: Int
    @Binding var rangeEnd: Int
    var isTextFieldActive: FocusState<Bool>.Binding
    let isPickDisabled: Bool
    let result: String
    let action: () -> Void

    func body(content: Content) -> some View {
        switch mode {
        case .number:
            content.toolBottomSheet(
                text: "Shared.Pick",
                icon: "sparkles",
                action: action,
                disabled: isPickDisabled,
                copyValue: result
            ) {
                HStack(spacing: 10) {
                    Text("Shared.RangeFrom")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                    TextField("", value: $rangeStart, format: .number)
                        .limitInputLength(value: $rangeStart, length: 17)
                        .keyboardType(.numberPad)
                        .focused(isTextFieldActive)
                        .font(.body.weight(.semibold).monospacedDigit())
                        .multilineTextAlignment(.trailing)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
                    Text("Shared.RangeTo")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                    TextField("", value: $rangeEnd, format: .number)
                        .limitInputLength(value: $rangeEnd, length: 17)
                        .keyboardType(.numberPad)
                        .focused(isTextFieldActive)
                        .font(.body.weight(.semibold).monospacedDigit())
                        .multilineTextAlignment(.trailing)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
                    if isTextFieldActive.wrappedValue {
                        Button {
                            isTextFieldActive.wrappedValue = false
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
        case .letter:
            content.toolBottomSheet(
                text: "Shared.Pick",
                icon: "sparkles",
                action: action,
                copyValue: result
            )
        }
    }
}

extension View {
    func limitInputLength(value: Binding<Int>, length: Int) -> some View {
        self.modifier(TextFieldLimitModifer(value: value, length: length))
    }
}
