import Foundation

class NavigationManager: ObservableObject {

    @Published var randomlyTabPath: [ViewPath] = []

    func open(_ url: URL) {
        guard let destination = ViewPath(url: url) else { return }
        randomlyTabPath = [destination]
    }
}
