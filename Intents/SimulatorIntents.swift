//
//  SimulatorIntents.swift
//  Intents
//
//  Created by シン・ジャスティン on 2026/12/13.
//

import AppIntents
import Foundation

// MARK: - Flip Coin

struct FlipCoin: AppIntent {
    static var title: LocalizedStringResource { "Intent.FlipCoin.Title" }
    static var description: IntentDescription { "Intent.FlipCoin.Description" }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let result = Bool.random()
            ? String(localized: "Intent.FlipCoin.Heads")
            : String(localized: "Intent.FlipCoin.Tails")
        return .result(value: result)
    }
}

// MARK: - Roll Dice

struct RollDice: AppIntent {
    static var title: LocalizedStringResource { "Intent.RollDice.Title" }
    static var description: IntentDescription { "Intent.RollDice.Description" }

    @Parameter(title: "Intent.RollDice.Count", default: 1, inclusiveRange: (1, 100))
    var count: Int

    @Parameter(title: "Intent.RollDice.Sides", default: 6, inclusiveRange: (2, 100))
    var sides: Int

    func perform() async throws -> some IntentResult & ReturnsValue<[Int]> {
        guard count >= 1, sides >= 2 else {
            throw IntentError.invalidRange
        }
        let rolls = (0..<count).map { _ in Int.random(in: 1...sides) }
        return .result(value: rolls)
    }
}

// MARK: - Draw Card

struct DrawCard: AppIntent {
    static var title: LocalizedStringResource { "Intent.DrawCard.Title" }
    static var description: IntentDescription { "Intent.DrawCard.Description" }

    @Parameter(title: "Intent.DrawCard.Count", default: 1, inclusiveRange: (1, 54))
    var count: Int

    @Parameter(title: "Intent.DrawCard.IncludeJokers", default: false)
    var includeJokers: Bool

    private static let suits: [String] = [
        "Intent.DrawCard.Suit.Club",
        "Intent.DrawCard.Suit.Diamond",
        "Intent.DrawCard.Suit.Heart",
        "Intent.DrawCard.Suit.Spade"
    ]

    private static let ranks: [String] = [
        "Intent.DrawCard.Rank.1",
        "Intent.DrawCard.Rank.2",
        "Intent.DrawCard.Rank.3",
        "Intent.DrawCard.Rank.4",
        "Intent.DrawCard.Rank.5",
        "Intent.DrawCard.Rank.6",
        "Intent.DrawCard.Rank.7",
        "Intent.DrawCard.Rank.8",
        "Intent.DrawCard.Rank.9",
        "Intent.DrawCard.Rank.10",
        "Intent.DrawCard.Rank.11",
        "Intent.DrawCard.Rank.12",
        "Intent.DrawCard.Rank.13"
    ]

    func perform() async throws -> some IntentResult & ReturnsValue<[String]> {
        let maxCards = includeJokers ? 54 : 52
        guard count >= 1, count <= maxCards else {
            throw IntentError.invalidCount
        }

        let format = String(localized: "Intent.DrawCard.CardNameFormat")
        var deck: [String] = []
        deck.reserveCapacity(maxCards)

        for suitKey in Self.suits {
            let suit = String(localized: String.LocalizationValue(suitKey))
            for rankKey in Self.ranks {
                let rank = String(localized: String.LocalizationValue(rankKey))
                deck.append(String(format: format, suit, rank))
            }
        }

        if includeJokers {
            deck.append(String(localized: "Intent.DrawCard.RedJoker"))
            deck.append(String(localized: "Intent.DrawCard.BlackJoker"))
        }

        deck.shuffle()
        return .result(value: Array(deck.prefix(count)))
    }
}

// MARK: - Generate Passphrase

struct GeneratePassphrase: AppIntent {
    static var title: LocalizedStringResource { "Intent.GeneratePassphrase.Title" }
    static var description: IntentDescription { "Intent.GeneratePassphrase.Description" }

    @Parameter(title: "Intent.GeneratePassphrase.WordCount", default: 4, inclusiveRange: (2, 12))
    var wordCount: Int

    @Parameter(title: "Intent.GeneratePassphrase.Separator", default: "-")
    var separator: String

    @Parameter(title: "Intent.GeneratePassphrase.Capitalize", default: false)
    var capitalize: Bool

    @Parameter(title: "Intent.GeneratePassphrase.IncludeNumber", default: false)
    var includeNumber: Bool

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        guard wordCount >= 2 else {
            throw IntentError.invalidCount
        }
        guard let path = Bundle.main.path(forResource: "Wordlist-EN", ofType: "txt"),
              let wordlist = try? String(contentsOfFile: path, encoding: .utf8) else {
            throw IntentError.wordlistUnavailable
        }
        let words = wordlist.components(separatedBy: .newlines)
            .filter { $0.count >= 3 && $0.count <= 8 }
        guard !words.isEmpty else {
            throw IntentError.wordlistUnavailable
        }

        var selected = (0..<wordCount).compactMap { _ in words.randomElement() }
        if capitalize {
            selected = selected.map { $0.capitalizingFirst() }
        }
        if includeNumber, let randomIndex = selected.indices.randomElement() {
            selected[randomIndex] += String(Int.random(in: 0...9))
        }

        return .result(value: selected.joined(separator: separator))
    }
}
