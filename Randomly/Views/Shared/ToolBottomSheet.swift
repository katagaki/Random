import SwiftUI

struct ToolBottomSheet<Config: View>: View {

    let actionText: LocalizedStringKey
    let actionIcon: String
    let action: () -> Void
    let actionDisabled: Bool

    let copyValue: String?
    let copyHidden: Bool
    let copyDisabled: Bool
    let copyAction: (() -> Void)?

    let pasteAction: (() -> Void)?
    let pasteDisabled: Bool

    let secondaryActionText: LocalizedStringKey?
    let secondaryAction: (() -> Void)?
    let secondaryActionDisabled: Bool

    let hapticOnAction: Bool

    let hasConfig: Bool
    @ViewBuilder let config: () -> Config

    @State private var didCopy = false
    @State private var copyFeedbackTrigger: Int = 0
    @State private var copyResetTask: Task<Void, Never>?
    @State private var primaryFeedbackTrigger: Int = 0

    var body: some View {
        VStack(spacing: 0) {
            if hasConfig {
                VStack(alignment: .leading, spacing: 12) {
                    config()
                }
                .padding(.horizontal, 18)
                .padding(.top, 16)
                .padding(.bottom, 14)
                .frame(maxWidth: .infinity, alignment: .leading)

                Divider()
                    .padding(.horizontal, 16)
            }

            HStack(spacing: 10) {
                if !copyHidden, copyValue != nil || copyAction != nil {
                    Button(action: performCopy) {
                        Label(
                            didCopy ? .sharedCopied : .sharedCopy,
                            systemImage: didCopy ? "checkmark" : "doc.on.doc"
                        )
                        .contentTransition(.symbolEffect(.replace))
                        .font(.body.weight(.semibold))
                        .lineLimit(1)
                        .padding(.horizontal, 18)
                        .frame(minHeight: 48)
                        .background(.primary.opacity(0.08), in: Capsule())
                        .foregroundStyle(didCopy ? Color.accentColor : Color.primary)
                    }
                    .buttonStyle(.plain)
                    .disabled(copyDisabled)
                    .opacity(copyDisabled ? 0.4 : 1)
                    .sensoryFeedback(.success, trigger: copyFeedbackTrigger)
                }

                if let pasteAction {
                    Button(action: pasteAction) {
                        Label(.sharedPaste, systemImage: "doc.on.clipboard")
                            .font(.body.weight(.semibold))
                            .lineLimit(1)
                            .padding(.horizontal, 16)
                            .frame(minHeight: 48)
                            .background(.primary.opacity(0.08), in: Capsule())
                            .foregroundStyle(.primary)
                    }
                    .buttonStyle(.plain)
                    .disabled(pasteDisabled)
                    .opacity(pasteDisabled ? 0.4 : 1)
                }

                if let secondaryActionText, let secondaryAction {
                    Button(action: secondaryAction) {
                        Text(secondaryActionText)
                            .font(.body.weight(.semibold))
                            .lineLimit(1)
                            .padding(.horizontal, 18)
                            .frame(minHeight: 48)
                            .background(.primary.opacity(0.08), in: Capsule())
                            .foregroundStyle(.primary)
                    }
                    .buttonStyle(.plain)
                    .disabled(secondaryActionDisabled)
                    .opacity(secondaryActionDisabled ? 0.4 : 1)
                }

                Button {
                    action()
                    if hapticOnAction {
                        primaryFeedbackTrigger += 1
                    }
                } label: {
                    Text(actionText)
                        .font(.body.weight(.semibold))
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(Color.accentColor, in: Capsule())
                        .foregroundStyle(.white)
                }
                .buttonStyle(.plain)
                .disabled(actionDisabled)
                .opacity(actionDisabled ? 0.45 : 1)
                .sensoryFeedback(.impact(weight: .light), trigger: primaryFeedbackTrigger)
            }
            .padding(12)
        }
        .frame(maxWidth: 520)
        .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 30, style: .continuous))
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }

    private func performCopy() {
        if let copyAction {
            copyAction()
        } else if let copyValue {
            UIPasteboard.general.string = copyValue
        }
        copyFeedbackTrigger += 1
        withAnimation(.snappy(duration: 0.2)) {
            didCopy = true
        }
        copyResetTask?.cancel()
        copyResetTask = Task {
            try? await Task.sleep(for: .seconds(1.5))
            guard !Task.isCancelled else { return }
            withAnimation(.snappy(duration: 0.2)) {
                didCopy = false
            }
        }
    }
}

extension View {

    func toolBottomSheet<Config: View>(
        text: LocalizedStringKey,
        icon: String,
        action: @escaping () -> Void,
        disabled: Bool = false,
        copyValue: String? = nil,
        copyHidden: Bool = false,
        copyDisabled: Bool = false,
        copyAction: (() -> Void)? = nil,
        pasteAction: (() -> Void)? = nil,
        pasteDisabled: Bool = false,
        secondaryActionText: LocalizedStringKey? = nil,
        secondaryAction: (() -> Void)? = nil,
        secondaryActionDisabled: Bool = false,
        hapticOnAction: Bool = true,
        @ViewBuilder config: @escaping () -> Config
    ) -> some View {
        safeAreaInset(edge: .bottom) {
            ToolBottomSheet(
                actionText: text,
                actionIcon: icon,
                action: action,
                actionDisabled: disabled,
                copyValue: copyValue,
                copyHidden: copyHidden,
                copyDisabled: copyDisabled,
                copyAction: copyAction,
                pasteAction: pasteAction,
                pasteDisabled: pasteDisabled,
                secondaryActionText: secondaryActionText,
                secondaryAction: secondaryAction,
                secondaryActionDisabled: secondaryActionDisabled,
                hapticOnAction: hapticOnAction,
                hasConfig: true,
                config: config
            )
        }
    }

    func toolBottomSheet(
        text: LocalizedStringKey,
        icon: String,
        action: @escaping () -> Void,
        disabled: Bool = false,
        copyValue: String? = nil,
        copyHidden: Bool = false,
        copyDisabled: Bool = false,
        copyAction: (() -> Void)? = nil,
        pasteAction: (() -> Void)? = nil,
        pasteDisabled: Bool = false,
        secondaryActionText: LocalizedStringKey? = nil,
        secondaryAction: (() -> Void)? = nil,
        secondaryActionDisabled: Bool = false,
        hapticOnAction: Bool = true
    ) -> some View {
        safeAreaInset(edge: .bottom) {
            ToolBottomSheet(
                actionText: text,
                actionIcon: icon,
                action: action,
                actionDisabled: disabled,
                copyValue: copyValue,
                copyHidden: copyHidden,
                copyDisabled: copyDisabled,
                copyAction: copyAction,
                pasteAction: pasteAction,
                pasteDisabled: pasteDisabled,
                secondaryActionText: secondaryActionText,
                secondaryAction: secondaryAction,
                secondaryActionDisabled: secondaryActionDisabled,
                hapticOnAction: hapticOnAction,
                hasConfig: false,
                config: { EmptyView() }
            )
        }
    }
}
