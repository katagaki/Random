import SwiftUI

@main
struct RandomlyApp: App {

    @StateObject var navigationManager = NavigationManager()

    var body: some Scene {
        WindowGroup {
            RandomlyView()
                .copyToastOverlay()
                .environmentObject(navigationManager)
                .onOpenURL { url in
                    navigationManager.open(url)
                }
        }
    }
}
