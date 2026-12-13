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

    let hasConfig: Bool
    @ViewBuilder let config: () -> Config

    @State private var didCopy = false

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
                            didCopy ? "Copied" : "Shared.Copy",
                            systemImage: didCopy ? "checkmark" : "doc.on.doc"
                        )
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

                Button(action: action) {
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
        withAnimation(.snappy(duration: 0.2)) {
            didCopy = true
        }
        Task {
            try? await Task.sleep(for: .seconds(1.2))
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
        secondaryActionDisabled: Bool = false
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
                hasConfig: false,
                config: { EmptyView() }
            )
        }
    }
}
