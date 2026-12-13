//
//  ActionBar.swift
//  Random
//
//  Created by シンジャスティン on 2023/08/28.
//

import SwiftUI

struct ActionBar: View {

    @State var primaryActionText: LocalizedStringKey
    @State var primaryActionIconName: String
    @Binding var copyDisabled: Bool
    @State var copyHidden: Bool = false
    @Binding var primaryActionDisabled: Bool
    var primaryAction: () -> Void
    var copyAction: (() -> Void)?

    @State private var showCopyConfirmation: Bool = false
    @State private var copyFeedbackTrigger: Int = 0
    @State private var copyResetTask: Task<Void, Never>?
    @State private var primaryFeedbackTrigger: Int = 0

    var body: some View {
        HStack(alignment: .center, spacing: 8.0) {
            copyButton()
            primaryActionButton()
                .layoutPriority(1)
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    func copyButton() -> some View {
        if !copyHidden {
            Button {
                if let copyAction = copyAction {
                    copyAction()
                    triggerCopyConfirmation()
                }
            } label: {
                Image(systemName: showCopyConfirmation ? "checkmark" : "doc.on.doc")
                    .contentTransition(.symbolEffect(.replace))
                    .padding(.horizontal, 4.0)
                    .frame(width: 42.0, height: 42.0, alignment: .center)
            }
            .accessibilityLabel(Text(showCopyConfirmation ? .sharedCopied : .sharedCopy))
            .buttonStyle(.bordered)
            .clipShape(Circle())
            .disabled(copyDisabled)
            .sensoryFeedback(.success, trigger: copyFeedbackTrigger)
        }
    }

    @ViewBuilder
    func primaryActionButton() -> some View {
        Button {
            primaryAction()
            primaryFeedbackTrigger += 1
        } label: {
            Label(primaryActionText, systemImage: primaryActionIconName)
                .bold()
                .padding(.horizontal, 4.0)
                .frame(maxWidth: .infinity, minHeight: 42.0)
        }
        .buttonStyle(.borderedProminent)
        .clipShape(RoundedRectangle(cornerRadius: 99))
        .disabled(primaryActionDisabled)
        .sensoryFeedback(.impact(weight: .light), trigger: primaryFeedbackTrigger)
    }

    @ViewBuilder
    func secondaryAction<Content>(_ secondaryActionButton: @escaping () -> Content) -> some View where Content: View {
        HStack(alignment: .center, spacing: 8.0) {
            copyButton()
            secondaryActionButton()
                .layoutPriority(1)
            primaryActionButton()
                .layoutPriority(1)
        }
        .frame(maxWidth: .infinity)
    }

    private func triggerCopyConfirmation() {
        copyFeedbackTrigger += 1
        showCopyConfirmation = true
        copyResetTask?.cancel()
        copyResetTask = Task {
            try? await Task.sleep(for: .seconds(1.5))
            guard !Task.isCancelled else { return }
            showCopyConfirmation = false
        }
    }
}

struct CopyToolbarButton: View {
    var disabled: Bool = false
    var action: () -> Void

    @State private var showConfirmation: Bool = false
    @State private var feedbackTrigger: Int = 0
    @State private var resetTask: Task<Void, Never>?

    var body: some View {
        Button {
            action()
            feedbackTrigger += 1
            showConfirmation = true
            resetTask?.cancel()
            resetTask = Task {
                try? await Task.sleep(for: .seconds(1.5))
                guard !Task.isCancelled else { return }
                showConfirmation = false
            }
        } label: {
            Label(
                showConfirmation ? .sharedCopied : .sharedCopy,
                systemImage: showConfirmation ? "checkmark" : "doc.on.doc"
            )
            .contentTransition(.symbolEffect(.replace))
        }
        .disabled(disabled)
        .sensoryFeedback(.success, trigger: feedbackTrigger)
    }
}

struct ActionBarModifier: ViewModifier {
    var text: String
    var icon: String
    var action: (() -> Void)
    @Binding var disabled: Bool

    var copyValue: Binding<Any>?
    @State var copyHidden: Bool = false
    var copyDisabled: Binding<Bool>?

    var pasteAction: (() -> Void)?
    var pasteDisabled: Binding<Bool>?
    var hapticOnAction: Bool = true

    @State private var primaryFeedbackTrigger: Int = 0

    func body(content: Content) -> some View {
        content
            .toolbar {
                if !copyHidden, copyValue != nil {
                    ToolbarItem(placement: .bottomBar) {
                        CopyToolbarButton(
                            disabled: copyDisabled?.wrappedValue ?? false,
                            action: copy
                        )
                    }
                }
                if let pasteAction {
                    ToolbarItem(placement: .bottomBar) {
                        Button(action: pasteAction) {
                            Label(.sharedPaste, systemImage: "doc.on.clipboard")
                        }
                        .disabled(pasteDisabled?.wrappedValue ?? false)
                    }
                }
                ToolbarItem(placement: .bottomBar) {
                    Button(
                        LocalizedStringKey(text),
                        systemImage: icon,
                        action: {
                            action()
                            if hapticOnAction {
                                primaryFeedbackTrigger += 1
                            }
                        }
                    )
                    .buttonStyle(.glassProminent)
                    .disabled(disabled)
                    .sensoryFeedback(.impact(weight: .light), trigger: primaryFeedbackTrigger)
                }
            }
    }

    func copy() {
        if let copyValue = copyValue {
            UIPasteboard.general.string = "\(copyValue.wrappedValue)"
        }
    }
}

extension View {
    /// Adds an action bar to the view
    func actionBar(
        text: String,
        icon: String,
        action: @escaping () -> Void,
        disabled: Binding<Bool>,
        copyValue: Binding<Any>? = nil,
        copyHidden: Bool = false,
        copyDisabled: Binding<Bool>? = .constant(false),
        pasteAction: (() -> Void)? = nil,
        pasteDisabled: Binding<Bool>? = .constant(false),
        hapticOnAction: Bool = true
    ) -> some View {
        modifier(
            ActionBarModifier(
                text: text,
                icon: icon,
                action: action,
                disabled: disabled,
                copyValue: copyValue,
                copyHidden: copyHidden,
                copyDisabled: copyDisabled,
                pasteAction: pasteAction,
                pasteDisabled: pasteDisabled,
                hapticOnAction: hapticOnAction
            )
        )
    }
}
