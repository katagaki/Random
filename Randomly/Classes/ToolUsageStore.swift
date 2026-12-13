//
//  ToolUsageStore.swift
//  Random
//

import Foundation

@MainActor
final class ToolUsageStore: ObservableObject {

    private static let favoritesKey = "Randomly.FavoriteTools"
    private static let recentsKey = "Randomly.RecentTools"
    private static let recentSearchesKey = "Randomly.RecentSearches"
    private static let maxRecents = 6
    private static let maxRecentSearches = 6

    private let defaults: UserDefaults

    @Published private(set) var favoritePaths: [ViewPath]
    @Published private(set) var recentPaths: [ViewPath]
    @Published private(set) var recentSearches: [String]

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.favoritePaths = Self.loadPaths(key: Self.favoritesKey, from: defaults)
        self.recentPaths = Self.loadPaths(key: Self.recentsKey, from: defaults)
        self.recentSearches = defaults.stringArray(forKey: Self.recentSearchesKey) ?? []
    }

    var favoriteTools: [ToolItem] {
        favoritePaths.compactMap { ToolCatalog.tool(for: $0) }
    }

    var recentTools: [ToolItem] {
        recentPaths.compactMap { ToolCatalog.tool(for: $0) }
    }

    func isFavorite(_ path: ViewPath) -> Bool {
        favoritePaths.contains(ToolCatalog.canonicalPath(for: path))
    }

    func toggleFavorite(_ path: ViewPath) {
        let canonical = ToolCatalog.canonicalPath(for: path)
        if let index = favoritePaths.firstIndex(of: canonical) {
            favoritePaths.remove(at: index)
        } else if ToolCatalog.tool(for: canonical) != nil {
            favoritePaths.append(canonical)
        }
        savePaths(favoritePaths, key: Self.favoritesKey)
    }

    func recordRecent(_ path: ViewPath) {
        let canonical = ToolCatalog.canonicalPath(for: path)
        guard ToolCatalog.tool(for: canonical) != nil else { return }
        recentPaths.removeAll { $0 == canonical }
        recentPaths.insert(canonical, at: 0)
        if recentPaths.count > Self.maxRecents {
            recentPaths = Array(recentPaths.prefix(Self.maxRecents))
        }
        savePaths(recentPaths, key: Self.recentsKey)
    }

    func clearRecents() {
        recentPaths.removeAll()
        savePaths(recentPaths, key: Self.recentsKey)
    }

    func recordSearch(_ query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        recentSearches.removeAll { $0.localizedCaseInsensitiveCompare(trimmed) == .orderedSame }
        recentSearches.insert(trimmed, at: 0)
        if recentSearches.count > Self.maxRecentSearches {
            recentSearches = Array(recentSearches.prefix(Self.maxRecentSearches))
        }
        defaults.set(recentSearches, forKey: Self.recentSearchesKey)
    }

    func removeSearch(_ query: String) {
        recentSearches.removeAll { $0 == query }
        defaults.set(recentSearches, forKey: Self.recentSearchesKey)
    }

    func clearSearches() {
        recentSearches.removeAll()
        defaults.set(recentSearches, forKey: Self.recentSearchesKey)
    }

    private func savePaths(_ paths: [ViewPath], key: String) {
        defaults.set(paths.map(\.rawValue), forKey: key)
    }

    private static func loadPaths(key: String, from defaults: UserDefaults) -> [ViewPath] {
        guard let rawValues = defaults.stringArray(forKey: key) else { return [] }
        return rawValues.compactMap { ViewPath(rawValue: $0) }
    }
}
