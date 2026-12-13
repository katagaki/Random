//
//  ExtraGeneratorIntents.swift
//  Intents
//
//  Created by シン・ジャスティン on 2026/12/13.
//

import AppIntents
import Foundation

// MARK: - Generate Number Sequence

struct GenerateNumberSequence: AppIntent {
    static var title: LocalizedStringResource { "Intent.GenerateNumberSequence.Title" }
    static var description: IntentDescription { "Intent.GenerateNumberSequence.Description" }

    @Parameter(title: "Intent.GenerateNumberSequence.Count", default: 5, inclusiveRange: (1, 100))
    var count: Int

    @Parameter(title: "Intent.GenerateNumber.Minimum", default: 1)
    var minimum: Int

    @Parameter(title: "Intent.GenerateNumber.Maximum", default: 100)
    var maximum: Int

    func perform() async throws -> some IntentResult & ReturnsValue<[Int]> {
        guard maximum >= minimum else {
            throw IntentError.invalidRange
        }
        guard count >= 1 else {
            throw IntentError.invalidCount
        }
        let numbers = (0..<count).map { _ in Int.random(in: minimum...maximum) }
        return .result(value: numbers)
    }
}

// MARK: - Select Word from Text

enum WordSelectionModeOption: String, AppEnum {
    case automatic
    case english
    case kanjiOnly
    case particleBestAttempt

    static var typeDisplayRepresentation: TypeDisplayRepresentation { "Intent.SelectWordFromText.Mode" }
    static var caseDisplayRepresentations: [WordSelectionModeOption: DisplayRepresentation] {
        [
            .automatic: "Intent.SelectWordFromText.Mode.Automatic",
            .english: "Intent.SelectWordFromText.Mode.English",
            .kanjiOnly: "Intent.SelectWordFromText.Mode.KanjiOnly",
            .particleBestAttempt: "Intent.SelectWordFromText.Mode.Particles"
        ]
    }
}

struct SelectWordFromText: AppIntent {
    static var title: LocalizedStringResource { "Intent.SelectWordFromText.Title" }
    static var description: IntentDescription { "Intent.SelectWordFromText.Description" }

    @Parameter(title: "Intent.SelectWordFromText.Text")
    var text: String

    @Parameter(title: "Intent.SelectWordFromText.Mode", default: .automatic)
    var mode: WordSelectionModeOption

    private static let japaneseKana = CharacterSet(charactersIn:
        "あいうえおぁぃぅぇぉかきくけこがぎぐげごさしすせそざじずぜぞたちつてとだぢづでどっ" +
        "なにぬねのはひふへほばびぶべぼぱぴぷぺぽまみむめもやゆよゃゅょらりるれろわゐゑをゎん" +
        "アイウエオァィゥェォカキクケコガギグゲゴヵサシスセソザジズゼゾタチツテトダヂヅデドッ" +
        "ナニヌネノハヒフヘホバビブベボパピプペポマミムメモヤユヨャュョラリルレロワヰヱヲヮン"
    )
    private static let japaneseParticles = CharacterSet(charactersIn: "がなにのはをも")
    private static let japaneseSymbols = CharacterSet(
        charactersIn: "　！”＃＄％＆’（）ー＝＾〜＼｜￥＠｀「「『［；＋：＊」』］、＜，。＞．・？／_"
    )

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let extracted = extractWords()
        guard let word = extracted.randomElement() else {
            throw IntentError.emptyInput
        }
        return .result(value: word.lowercased())
    }

    private func extractWords() -> [String] {
        let effectiveMode: WordSelectionModeOption
        if mode == .automatic {
            if Locale.current.language.languageCode == .japanese {
                effectiveMode = .kanjiOnly
            } else {
                effectiveMode = .english
            }
        } else {
            effectiveMode = mode
        }

        let components: [String]
        switch effectiveMode {
        case .automatic, .english:
            components = text.components(
                separatedBy: .letters.inverted.union(.whitespacesAndNewlines)
            )
        case .kanjiOnly:
            components = text.components(
                separatedBy: Self.japaneseKana
                    .union(Self.japaneseSymbols)
                    .union(.whitespacesAndNewlines)
            )
        case .particleBestAttempt:
            components = text.components(
                separatedBy: Self.japaneseParticles
                    .union(Self.japaneseSymbols)
                    .union(.whitespacesAndNewlines)
            )
        }
        return components.filter { !$0.isEmpty }
    }
}

// MARK: - Shuffle Letters

struct ShuffleLetters: AppIntent {
    static var title: LocalizedStringResource { "Intent.ShuffleLetters.Title" }
    static var description: IntentDescription { "Intent.ShuffleLetters.Description" }

    @Parameter(title: "Intent.ShuffleLetters.Text")
    var text: String

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        guard !text.isEmpty else {
            throw IntentError.emptyInput
        }
        return .result(value: String(text.shuffled()))
    }
}

// MARK: - Pick Month

struct PickMonth: AppIntent {
    static var title: LocalizedStringResource { "Intent.PickMonth.Title" }
    static var description: IntentDescription { "Intent.PickMonth.Description" }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let formatter = DateFormatter()
        let symbols = formatter.standaloneMonthSymbols ?? []
        guard let month = symbols.randomElement() else {
            throw IntentError.emptyInput
        }
        return .result(value: month)
    }
}

// MARK: - Pick Day of Week

struct PickDayOfWeek: AppIntent {
    static var title: LocalizedStringResource { "Intent.PickDayOfWeek.Title" }
    static var description: IntentDescription { "Intent.PickDayOfWeek.Description" }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let formatter = DateFormatter()
        let symbols = formatter.standaloneWeekdaySymbols ?? []
        guard let day = symbols.randomElement() else {
            throw IntentError.emptyInput
        }
        return .result(value: day)
    }
}
