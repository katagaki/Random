//
//  GeneratePasswordView.swift
//  Random
//
//  Created by シンジャスティン on 2023/08/28.
//

import SwiftUI

struct GeneratePasswordView: View {

    private enum PasswordStrength: Equatable {
        case weak
        case fair
        case strong
        case veryStrong

        var level: Int {
            switch self {
            case .weak: return 1
            case .fair: return 2
            case .strong: return 3
            case .veryStrong: return 4
            }
        }

        var color: Color {
            switch self {
            case .weak: return .red
            case .fair: return .orange
            case .strong: return .green
            case .veryStrong: return .teal
            }
        }

        var label: LocalizedStringKey {
            switch self {
            case .weak: return "Generate.Password.Strength.Weak"
            case .fair: return "Generate.Password.Strength.Fair"
            case .strong: return "Generate.Password.Strength.Strong"
            case .veryStrong: return "Generate.Password.Strength.VeryStrong"
            }
        }

        static func evaluate(password: String) -> PasswordStrength {
            var poolSize = 0
            if password.contains(where: \.isUppercase) { poolSize += 26 }
            if password.contains(where: \.isLowercase) { poolSize += 26 }
            if password.contains(where: \.isNumber) { poolSize += 10 }
            if password.contains(where: { !$0.isLetter && !$0.isNumber }) {
                poolSize += Password.Policy.containsSymbols.rawValue.count
            }
            guard poolSize > 0, !password.isEmpty else { return .weak }
            let entropy = Double(password.count) * log2(Double(poolSize))
            switch entropy {
            case ..<100: return .weak
            case 100..<192: return .fair
            case 192..<256: return .strong
            default: return .veryStrong
            }
        }
    }

    @StateObject private var password = Password(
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

    private var passwordFontSize: CGFloat {
        switch password.generated.count {
        case ...24: return 36
        case ...48: return 28
        default: return 22
        }
    }

    private var maxLineLength: Int {
        password.generated.count <= 24 ? 12 : 16
    }

    private var strength: PasswordStrength {
        PasswordStrength.evaluate(password: password.generated)
    }

    var body: some View {
        ScrollView(.vertical) {
            VStack(alignment: .leading, spacing: 16) {
                Text(password.attributed(maxLineLength: maxLineLength))
                    .font(.system(size: passwordFontSize, weight: .heavy, design: .monospaced))
                    .lineSpacing(4)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .contentTransition(.numericText())

                if !password.generated.isEmpty {
                    strengthIndicator
                        .transition(.opacity)
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .containerRelativeFrame(.vertical)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .tapToCopy(password.generated)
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

    private var strengthIndicator: some View {
        HStack(spacing: 8) {
            HStack(spacing: 3) {
                ForEach(0..<4, id: \.self) { index in
                    Capsule()
                        .fill(index < strength.level ? strength.color : Color.primary.opacity(0.12))
                        .frame(width: 14, height: 4)
                }
            }
            Text(strength.label)
                .font(.caption.weight(.semibold))
                .foregroundStyle(strength.color)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(strength.color.opacity(0.12), in: Capsule())
        .animation(.snappy(duration: 0.25), value: strength)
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
