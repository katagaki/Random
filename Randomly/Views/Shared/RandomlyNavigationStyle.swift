import SwiftUI

struct RandomlyNavigationStyle: ViewModifier {
    let title: LocalizedStringKey

    func body(content: Content) -> some View {
        content
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
    }
}

extension View {
    func randomlyNavigation(title: LocalizedStringKey) -> some View {
        modifier(RandomlyNavigationStyle(title: title))
    }
}
