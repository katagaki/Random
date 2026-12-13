//
//  NavigationManager.swift
//  Random
//
//  Created by シンジャスティン on 2023/08/30.
//

import Foundation

class NavigationManager: ObservableObject {

    @Published var randomlyTabPath: [ViewPath] = []
    @Published var moreTabPath: [ViewPath] = []

    func popToRoot(for tab: TabType) {
        switch tab {
        case .randomly:
            randomlyTabPath.removeAll()
        case .more:
            moreTabPath.removeAll()
        }
    }

    func push(_ viewPath: ViewPath, for tab: TabType) {
        switch tab {
        case .randomly:
            randomlyTabPath.append(viewPath)
        case .more:
            moreTabPath.append(viewPath)
        }
    }

    func pop(for tab: TabType) {
        switch tab {
        case .randomly:
            if !randomlyTabPath.isEmpty {
                randomlyTabPath.removeLast()
            }
        case .more:
            if !moreTabPath.isEmpty {
                moreTabPath.removeLast()
            }
        }
    }

    func open(_ url: URL) {
        guard let destination = ViewPath(url: url) else { return }
        randomlyTabPath = [destination]
    }
}
