import SwiftUI

struct ProminentPillButtonStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .buttonStyle(.borderedProminent)
            .clipShape(RoundedRectangle(cornerRadius: 99))
    }
}

extension View {
    func prominentPillButton() -> some View {
        modifier(ProminentPillButtonStyle())
    }
}
