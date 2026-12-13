//
//  NavigationManager.swift
//  Random
//
//  Created by シンジャスティン on 2023/08/30.
//

import Foundation

class NavigationManager: ObservableObject {

    @Published var randomlyTabPath: [ViewPath] = []

    func open(_ url: URL) {
        guard let destination = ViewPath(url: url) else { return }
        randomlyTabPath = [destination]
    }
}
