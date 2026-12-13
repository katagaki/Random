import SwiftUI

extension View {
    func animateChange(_ action: @escaping () -> Void) {
        withAnimation(.default.speed(2)) {
            action()
        }
    }
}
