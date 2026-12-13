//
//  GeneratePasswordView.swift
//  Random
//
//  Created by シンジャスティン on 2023/08/28.
//

import SwiftUI

struct GeneratePasswordView: View {

    @ObservedObject var password = Password(
        forPolicies: [.containsUppercase, .containsLowercase, .containsNumbers, .containsSymbols],
        withMinLength: 8,
        withMaxLength: 20
    )
    @State var minLength: Float = 8
    @State var maxLength: Float = 20
    @State var useLowercase: Bool = true
    @State var useUppercase: Bool = true
    @State var useNumbers: Bool = true
    @State var useSymbols: Bool = true
    @State private var history: [ResultHistoryItem] = []

    var body: some View {
        ScrollView(.horizontal) {
            Text(password.attributed())
                .font(.system(size: 50, weight: .heavy, design: .monospaced))
                .lineLimit(1)
                .textSelection(.enabled)
                .padding()
                .contentTransition(.numericText())
        }
        .scrollIndicators(.hidden)
        .tapToCopy(password.generated)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onChange(of: useUppercase) {
            evaluatePasswordPolicy()
        }
        .onChange(of: useLowercase) {
            evaluatePasswordPolicy()
        }
        .onChange(of: useNumbers) {
            evaluatePasswordPolicy()
        }
        .onChange(of: useSymbols) {
            evaluatePasswordPolicy()
        }
        .onChange(of: password.isAnimating) { _, isAnimating in
            if !isAnimating {
                history.record(password.generated)
            }
        }
        .onAppear {
            history.record(password.generated)
        }
        .randomlyNavigation(title: "Generate.Password.ViewTitle")
        .resultHistory($history) { item in
            animateChange {
                password.generated = item.value
            }
        }
        .toolBottomSheet(
            text: "Shared.Generate",
            icon: "sparkles",
            action: { password.regenerate(animated: true) },
            disabled: password.isAnimating || maxLength < minLength ||
                (!useUppercase && !useLowercase && !useNumbers && !useSymbols),
            copyValue: password.generated
        ) {
            VStack(alignment: .leading, spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Generate.Password.MinLength.\(String(Int(minLength)))")
                        .font(.subheadline.weight(.medium))
                    Slider(value: $minLength, in: 8...128, step: 1) { _ in
                        password.minLength = Int(minLength)
                    }
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("Generate.Password.MaxLength.\(String(Int(maxLength)))")
                        .font(.subheadline.weight(.medium))
                    Slider(value: $maxLength, in: 8...128, step: 1) { _ in
                        password.maxLength = Int(maxLength)
                    }
                }
                Divider()
                HStack(spacing: 8) {
                    policyChip("A–Z", isOn: $useUppercase)
                    policyChip("a–z", isOn: $useLowercase)
                    policyChip("0–9", isOn: $useNumbers)
                    policyChip("!#$", isOn: $useSymbols)
                }
            }
        }
    }

    private func policyChip(_ label: String, isOn: Binding<Bool>) -> some View {
        Button {
            isOn.wrappedValue.toggle()
        } label: {
            Text(label)
                .font(.caption.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(
                    isOn.wrappedValue ? Color.accentColor.opacity(0.18) : Color.primary.opacity(0.06),
                    in: Capsule()
                )
                .foregroundStyle(isOn.wrappedValue ? Color.accentColor : Color.secondary)
        }
        .buttonStyle(.plain)
    }

    func evaluatePasswordPolicy() {
        var policies: [Password.Policy] = []
        if useUppercase { policies.append(.containsUppercase) }
        if useLowercase { policies.append(.containsLowercase) }
        if useNumbers { policies.append(.containsNumbers) }
        if useSymbols { policies.append(.containsSymbols) }
        password.policies.removeAll()
        password.policies.append(contentsOf: policies)
    }

}
