//
//  DictionaryIntents.swift
//  Intents
//
//  Created by シン・ジャスティン on 2026/12/13.
//

import AppIntents
import Foundation

// MARK: - Dictionary Sort By

enum DictionarySortBy: String, AppEnum {
    case key
    case value

    static var typeDisplayRepresentation: TypeDisplayRepresentation { "Intent.SortDictionary.SortBy" }
    static var caseDisplayRepresentations: [DictionarySortBy: DisplayRepresentation] {
        [
            .key: "Intent.SortDictionary.SortBy.Key",
            .value: "Intent.SortDictionary.SortBy.Value"
        ]
    }
}

// MARK: - Shuffle Dictionary

struct ShuffleDictionary: AppIntent {
    static var title: LocalizedStringResource { "Intent.ShuffleDictionary.Title" }
    static var description: IntentDescription { "Intent.ShuffleDictionary.Description" }

    @Parameter(title: "Intent.Dictionary.Entries")
    var entries: [String]

    func perform() async throws -> some IntentResult & ReturnsValue<[String]> {
        guard !entries.isEmpty else {
            throw IntentError.emptyInput
        }
        let parsed = entries.map(DictionaryEntry.parse).shuffled()
        return .result(value: parsed.map(\.formatted))
    }
}

// MARK: - Sort Dictionary

struct SortDictionary: AppIntent {
    static var title: LocalizedStringResource { "Intent.SortDictionary.Title" }
    static var description: IntentDescription { "Intent.SortDictionary.Description" }

    @Parameter(title: "Intent.Dictionary.Entries")
    var entries: [String]

    @Parameter(title: "Intent.SortDictionary.SortBy", default: .key)
    var sortBy: DictionarySortBy

    @Parameter(title: "Intent.SortOrder", default: .ascending)
    var order: SortOrderOption

    func perform() async throws -> some IntentResult & ReturnsValue<[String]> {
        guard !entries.isEmpty else {
            throw IntentError.emptyInput
        }
        let parsed = entries.map(DictionaryEntry.parse)
        let sorted = parsed.sorted { lhs, rhs in
            let left = sortBy == .key ? lhs.key : lhs.value
            let right = sortBy == .key ? rhs.key : rhs.value
            return order == .ascending ? left < right : left > right
        }
        return .result(value: sorted.map(\.formatted))
    }
}

// MARK: - Helper

private struct DictionaryEntry {
    let key: String
    let value: String
    let formatted: String

    static func parse(_ raw: String) -> DictionaryEntry {
        if let separatorIndex = raw.firstIndex(where: { $0 == ":" || $0 == "=" }) {
            let key = raw[..<separatorIndex].trimmingCharacters(in: .whitespaces)
            let value = raw[raw.index(after: separatorIndex)...].trimmingCharacters(in: .whitespaces)
            return DictionaryEntry(key: key, value: value, formatted: "\(key): \(value)")
        }
        let trimmed = raw.trimmingCharacters(in: .whitespaces)
        return DictionaryEntry(key: trimmed, value: "", formatted: trimmed)
    }
}
