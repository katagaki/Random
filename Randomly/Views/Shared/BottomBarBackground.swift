import SwiftUI

/// Applies bottom bar background styling with separator
struct BottomBarBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .glassEffect(.regular, in: .rect(cornerRadius: 38.0))
            .padding()
    }
}

extension View {
    /// Applies bottom bar background styling
    func bottomBarBackground() -> some View {
        modifier(BottomBarBackground())
    }
}
