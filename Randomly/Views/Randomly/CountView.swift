//
//  CountView.swift
//  Random
//
//  Created by シンジャスティン on 2023/08/26.
//

import SwiftUI

struct CountView: View {

    @State var mode: CountMode
    @State var useRange: Bool = false
    @State var rangeStart: Int = 1
    @State var rangeEnd: Int = 10
    @State var changeValue: Int = 1
    @State var startingValue: Int
    @State var currentValue: Int = 0
    @State var hasStarted: Bool = false
    @FocusState var isTextFieldActive: Bool

    init(mode: CountMode = .up) {
        self._mode = State(initialValue: mode)
        self._startingValue = State(initialValue: mode == .up ? 0 : 100)
    }

    var body: some View {
        LargeDisplayTextView(String(currentValue), fontSize: 200)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onChange(of: mode) { oldMode, newMode in
                if oldMode == .up && newMode == .down && startingValue == 0 {
                    startingValue = 100
                } else if oldMode == .down && newMode == .up && startingValue == 100 {
                    startingValue = 0
                }
            }
            .randomlyNavigation(title: "Count.ViewTitle")
            .safeAreaInset(edge: .bottom) {
                if !hasStarted {
                    ToolBottomSheet(
                        actionText: "Count.Start",
                        actionIcon: "play.fill",
                        action: start,
                        actionDisabled: useRange && rangeEnd <= rangeStart,
                        copyValue: nil,
                        copyHidden: true,
                        copyDisabled: true,
                        copyAction: nil,
                        pasteAction: nil,
                        pasteDisabled: true,
                        secondaryActionText: nil,
                        secondaryAction: nil,
                        secondaryActionDisabled: true,
                        hapticOnAction: true,
                        hasConfig: true
                    ) {
                        Picker("Count.Mode", selection: $mode) {
                            ForEach(CountMode.allCases, id: \.self) { countMode in
                                Text(LocalizedStringKey(countMode.rawValue)).tag(countMode)
                            }
                        }
                        .pickerStyle(.segmented)

                        HStack(spacing: 10) {
                            Text("Count.StartingValue")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.secondary)
                            Spacer()
                            TextField("", value: $startingValue, format: .number)
                                .keyboardType(.numberPad)
                                .focused($isTextFieldActive)
                                .font(.body.weight(.semibold).monospacedDigit())
                                .multilineTextAlignment(.trailing)
                                .frame(width: 100)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
                        }

                        Toggle(isOn: $useRange) {
                            Text("Count.UseRandomRange")
                                .font(.subheadline.weight(.medium))
                        }

                        if useRange {
                            RangeInputView(
                                label: mode == .up ? "Count.IncrementRange" : "Count.DecrementRange",
                                rangeStart: $rangeStart,
                                rangeEnd: $rangeEnd,
                                isTextFieldActive: $isTextFieldActive
                            )
                        } else {
                            HStack(spacing: 10) {
                                Text(mode == .up ? "Count.IncrementValue" : "Count.DecrementValue")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.secondary)
                                Spacer()
                                TextField("", value: $changeValue, format: .number)
                                    .keyboardType(.numberPad)
                                    .focused($isTextFieldActive)
                                    .font(.body.weight(.semibold).monospacedDigit())
                                    .multilineTextAlignment(.trailing)
                                    .frame(width: 100)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
                            }
                        }

                        if isTextFieldActive {
                            HStack {
                                Spacer()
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
                } else {
                    ToolBottomSheet(
                        actionText: mode == .up ? "Count.Increment" : "Count.Decrement",
                        actionIcon: mode == .up ? "plus" : "minus",
                        action: change,
                        actionDisabled: false,
                        copyValue: nil,
                        copyHidden: true,
                        copyDisabled: true,
                        copyAction: nil,
                        pasteAction: nil,
                        pasteDisabled: true,
                        secondaryActionText: "Shared.Reset",
                        secondaryAction: reset,
                        secondaryActionDisabled: false,
                        hapticOnAction: true,
                        hasConfig: false
                    ) {
                        EmptyView()
                    }
                }
            }
    }

    func start() {
        animateChange {
            currentValue = startingValue
            hasStarted = true
        }
    }

    func reset() {
        animateChange {
            startingValue = currentValue
            hasStarted = false
        }
    }

    func change() {
        animateChange {
            if useRange {
                let randomChange = Int.random(in: rangeStart...rangeEnd)
                if mode == .up {
                    currentValue += randomChange
                } else {
                    currentValue -= randomChange
                }
            } else {
                if mode == .up {
                    currentValue += changeValue
                } else {
                    currentValue -= changeValue
                }
            }
        }
    }
}
