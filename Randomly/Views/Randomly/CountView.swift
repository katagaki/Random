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
    @State private var countFeedbackTrigger: Int = 0

    init(mode: CountMode = .up) {
        self._mode = State(initialValue: mode)
        self._startingValue = State(initialValue: mode == .up ? 0 : 100)
    }

    var body: some View {
        VStack(alignment: .center, spacing: 8.0) {
            Spacer()
            LargeDisplayTextView(
                String(currentValue),
                fontSize: 200
            )
            Spacer()

            if !hasStarted {
                Divider()
                VStack(alignment: .leading, spacing: 16.0) {
                    Picker("Count.Mode", selection: $mode) {
                        ForEach(CountMode.allCases, id: \.self) { countMode in
                            Text(LocalizedStringKey(countMode.rawValue)).tag(countMode)
                        }
                    }
                    .pickerStyle(.segmented)

                    VStack(alignment: .leading, spacing: 8.0) {
                        Text("Count.StartingValue")
                            .font(.body)
                            .bold()
                        TextField("", value: $startingValue, format: .number)
                            .textFieldStyle(.roundedBorder)
                            .keyboardType(.numberPad)
                            .focused($isTextFieldActive)
                    }

                    Toggle(isOn: $useRange) {
                        Text("Count.UseRandomRange")
                            .font(.body)
                            .bold()
                    }

                    if useRange {
                        RangeInputView(
                            label: mode == .up ? "Count.IncrementRange" : "Count.DecrementRange",
                            rangeStart: $rangeStart,
                            rangeEnd: $rangeEnd,
                            isTextFieldActive: $isTextFieldActive
                        )
                    } else {
                        VStack(alignment: .leading, spacing: 8.0) {
                            Text(mode == .up ? "Count.IncrementValue" : "Count.DecrementValue")
                                .font(.body)
                                .bold()
                            TextField("", value: $changeValue, format: .number)
                                .textFieldStyle(.roundedBorder)
                                .keyboardType(.numberPad)
                                .focused($isTextFieldActive)
                        }
                    }

                    HStack {
                        Spacer()
                        if isTextFieldActive {
                            Button {
                                isTextFieldActive = false
                            } label: {
                                Label("Shared.Done", systemImage: "keyboard.chevron.compact.down")
                                    .labelStyle(.iconOnly)
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                }
                .padding()
            }
        }
        .onChange(of: mode) { oldMode, newMode in
            if oldMode == .up && newMode == .down && startingValue == 0 {
                startingValue = 100
            } else if oldMode == .down && newMode == .up && startingValue == 100 {
                startingValue = 0
            }
        }
        .randomlyNavigation(title: "Count.ViewTitle")
        .toolbar {
            if !hasStarted {
                ToolbarItemGroup(placement: .bottomBar) {
                    Button("Count.Start", systemImage: "play.fill") {
                        start()
                        countFeedbackTrigger += 1
                    }
                    .buttonStyle(.glassProminent)
                    .disabled(useRange && rangeEnd <= rangeStart)
                    .sensoryFeedback(.impact(weight: .light), trigger: countFeedbackTrigger)
                }
            } else {
                ToolbarItemGroup(placement: .bottomBar) {
                    Button("Shared.Reset", systemImage: "arrow.counterclockwise") {
                        reset()
                    }
                }
                ToolbarItemGroup(placement: .bottomBar) {
                    Button(
                        mode == .up ? "Count.Increment" : "Count.Decrement",
                        systemImage: mode == .up ? "plus" : "minus"
                    ) {
                        change()
                        countFeedbackTrigger += 1
                    }
                    .buttonStyle(.glassProminent)
                    .sensoryFeedback(.impact(weight: .light), trigger: countFeedbackTrigger)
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
