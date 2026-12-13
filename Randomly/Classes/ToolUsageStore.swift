//
//  ToolUsageStore.swift
//  Random
//

import Foundation

@MainActor
final class ToolUsageStore: ObservableObject {

    private static let favoritesKey = "Randomly.FavoriteTools"
    private static let recentsKey = "Randomly.RecentTools"
    private static let maxRecents = 6

    private let defaults: UserDefaults

    @Published private(set) var favoritePaths: [ViewPath]
    @Published private(set) var recentPaths: [ViewPath]

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.favoritePaths = Self.load(key: Self.favoritesKey, from: defaults)
        self.recentPaths = Self.load(key: Self.recentsKey, from: defaults)
    }

    var favoriteTools: [ToolItem] {
        favoritePaths.compactMap { ToolCatalog.tool(for: $0) }
    }

    var recentTools: [ToolItem] {
        recentPaths.compactMap { ToolCatalog.tool(for: $0) }
    }

    func isFavorite(_ path: ViewPath) -> Bool {
        favoritePaths.contains(path)
    }

    func toggleFavorite(_ path: ViewPath) {
        if let index = favoritePaths.firstIndex(of: path) {
            favoritePaths.remove(at: index)
        } else if ToolCatalog.tool(for: path) != nil {
            favoritePaths.append(path)
        }
        save(favoritePaths, key: Self.favoritesKey)
    }

    func recordRecent(_ path: ViewPath) {
        guard ToolCatalog.tool(for: path) != nil else { return }
        recentPaths.removeAll { $0 == path }
        recentPaths.insert(path, at: 0)
        if recentPaths.count > Self.maxRecents {
            recentPaths = Array(recentPaths.prefix(Self.maxRecents))
        }
        save(recentPaths, key: Self.recentsKey)
    }

    func clearRecents() {
        recentPaths.removeAll()
        save(recentPaths, key: Self.recentsKey)
    }

    private func save(_ paths: [ViewPath], key: String) {
        defaults.set(paths.map(\.rawValue), forKey: key)
    }

    private static func load(key: String, from defaults: UserDefaults) -> [ViewPath] {
        guard let rawValues = defaults.stringArray(forKey: key) else { return [] }
        return rawValues.compactMap { ViewPath(rawValue: $0) }
    }
}
