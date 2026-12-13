//
//  ListIntents.swift
//  Intents
//
//  Created by シン・ジャスティン on 2026/12/13.
//

import AppIntents
import Foundation

// MARK: - Sort Order

enum SortOrderOption: String, AppEnum {
    case ascending
    case descending

    static var typeDisplayRepresentation: TypeDisplayRepresentation { "Intent.SortOrder" }
    static var caseDisplayRepresentations: [SortOrderOption: DisplayRepresentation] {
        [
            .ascending: "Intent.SortOrder.Ascending",
            .descending: "Intent.SortOrder.Descending"
        ]
    }
}

// MARK: - Select Item from List

struct SelectItemFromList: AppIntent {
    static var title: LocalizedStringResource { "Intent.SelectItemFromList.Title" }
    static var description: IntentDescription { "Intent.SelectItemFromList.Description" }

    @Parameter(title: "Intent.List.Items")
    var items: [String]

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        guard let item = items.randomElement() else {
            throw IntentError.emptyInput
        }
        return .result(value: item)
    }
}

// MARK: - Select Group from List

struct SelectGroupFromList: AppIntent {
    static var title: LocalizedStringResource { "Intent.SelectGroupFromList.Title" }
    static var description: IntentDescription { "Intent.SelectGroupFromList.Description" }

    @Parameter(title: "Intent.List.Items")
    var items: [String]

    @Parameter(title: "Intent.SelectGroupFromList.Count", default: 2, inclusiveRange: (1, 1000))
    var count: Int

    func perform() async throws -> some IntentResult & ReturnsValue<[String]> {
        guard !items.isEmpty else {
            throw IntentError.emptyInput
        }
        guard count >= 1 else {
            throw IntentError.invalidCount
        }
        let selected = Array(items.shuffled().prefix(count))
        return .result(value: selected)
    }
}

// MARK: - Shuffle List

struct ShuffleList: AppIntent {
    static var title: LocalizedStringResource { "Intent.ShuffleList.Title" }
    static var description: IntentDescription { "Intent.ShuffleList.Description" }

    @Parameter(title: "Intent.List.Items")
    var items: [String]

    func perform() async throws -> some IntentResult & ReturnsValue<[String]> {
        guard !items.isEmpty else {
            throw IntentError.emptyInput
        }
        return .result(value: items.shuffled())
    }
}

// MARK: - Sort List

struct SortList: AppIntent {
    static var title: LocalizedStringResource { "Intent.SortList.Title" }
    static var description: IntentDescription { "Intent.SortList.Description" }

    @Parameter(title: "Intent.List.Items")
    var items: [String]

    @Parameter(title: "Intent.SortOrder", default: .ascending)
    var order: SortOrderOption

    func perform() async throws -> some IntentResult & ReturnsValue<[String]> {
        guard !items.isEmpty else {
            throw IntentError.emptyInput
        }
        let sorted = items.sorted { lhs, rhs in
            order == .ascending ? lhs < rhs : lhs > rhs
        }
        return .result(value: sorted)
    }
}

// MARK: - Group List

struct GroupList: AppIntent {
    static var title: LocalizedStringResource { "Intent.GroupList.Title" }
    static var description: IntentDescription { "Intent.GroupList.Description" }

    @Parameter(title: "Intent.List.Items")
    var items: [String]

    @Parameter(title: "Intent.GroupList.GroupCount", default: 2, inclusiveRange: (2, 100))
    var groupCount: Int

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        guard items.count >= 2 else {
            throw IntentError.insufficientItems
        }
        guard groupCount >= 2 else {
            throw IntentError.invalidCount
        }
        let effectiveCount = min(groupCount, items.count)
        let shuffled = items.shuffled()
        let groups: [[String]] = (0..<effectiveCount).map { index in
            shuffled.enumerated()
                .filter { $0.offset % effectiveCount == index }
                .map(\.element)
        }

        let headerFormat = String(localized: "Intent.GroupList.GroupHeader")
        var text = ""
        for (index, group) in groups.enumerated() {
            text += String(format: headerFormat, index + 1) + "\n"
            text += group.joined(separator: "\n")
            text += "\n\n"
        }
        return .result(value: text.trimmingCharacters(in: .whitespacesAndNewlines))
    }
}
