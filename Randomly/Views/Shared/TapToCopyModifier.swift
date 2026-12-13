import SwiftUI

@MainActor
@Observable
final class CopyToastManager {
    static let shared = CopyToastManager()

    var isPresented: Bool = false
    private var dismissTask: Task<Void, Never>?

    func show() {
        dismissTask?.cancel()
        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
            isPresented = true
        }
        dismissTask = Task {
            try? await Task.sleep(for: .seconds(1.5))
            guard !Task.isCancelled else { return }
            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                isPresented = false
            }
        }
    }
}

struct CopyToastOverlayModifier: ViewModifier {
    @State private var manager = CopyToastManager.shared

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                if manager.isPresented {
                    Label(.sharedCopied, systemImage: "checkmark")
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .glassEffect(.regular, in: .capsule)
                        .padding(.top, 52)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .allowsHitTesting(false)
                }
            }
    }
}

struct TapToCopyModifier: ViewModifier {
    let value: String
    let isEnabled: Bool

    @State private var feedbackTrigger: Int = 0

    func body(content: Content) -> some View {
        content
            .contentShape(Rectangle())
            .onTapGesture {
                guard isEnabled, !value.isEmpty else { return }
                UIPasteboard.general.string = value
                feedbackTrigger += 1
                CopyToastManager.shared.show()
            }
            .sensoryFeedback(.success, trigger: feedbackTrigger)
    }
}

extension View {
    func tapToCopy(_ value: String, enabled: Bool = true) -> some View {
        modifier(TapToCopyModifier(value: value, isEnabled: enabled))
    }

    func copyToastOverlay() -> some View {
        modifier(CopyToastOverlayModifier())
    }
}
