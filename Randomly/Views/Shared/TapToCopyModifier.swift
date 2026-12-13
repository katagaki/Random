import SwiftUI

struct TapToCopyModifier: ViewModifier {
    let value: String
    let isEnabled: Bool

    @State private var showCopied: Bool = false
    @State private var feedbackTrigger: Int = 0
    @State private var resetTask: Task<Void, Never>?

    func body(content: Content) -> some View {
        content
            .contentShape(Rectangle())
            .onTapGesture {
                guard isEnabled, !value.isEmpty else { return }
                UIPasteboard.general.string = value
                feedbackTrigger += 1
                withAnimation(.snappy(duration: 0.2)) {
                    showCopied = true
                }
                resetTask?.cancel()
                resetTask = Task {
                    try? await Task.sleep(for: .seconds(1.5))
                    guard !Task.isCancelled else { return }
                    withAnimation(.snappy(duration: 0.2)) {
                        showCopied = false
                    }
                }
            }
            .overlay(alignment: .bottom) {
                if showCopied {
                    Label(.sharedCopied, systemImage: "checkmark")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .glassEffect(.regular, in: .capsule)
                        .transition(.opacity.combined(with: .scale(scale: 0.9)))
                        .allowsHitTesting(false)
                        .offset(y: 12)
                }
            }
            .sensoryFeedback(.success, trigger: feedbackTrigger)
    }
}

extension View {
    func tapToCopy(_ value: String, enabled: Bool = true) -> some View {
        modifier(TapToCopyModifier(value: value, isEnabled: enabled))
    }
}
