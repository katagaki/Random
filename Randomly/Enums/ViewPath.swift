//
//  ViewPath.swift
//  Random
//
//  Created by シンジャスティン on 2023/08/30.
//

import Foundation

enum ViewPath: String, Codable, Hashable {
    case pickNumber
    case pickLetter
    case word
    case pickEmoji
    case pickDate
    case pickTime
    case pickCountry
    case generatePassword
    case generateColor
    case generateCoordinate
    case generateLoremIpsum
    case selectItemFromList
    case selectWordFromText
    case selectGroupFromList
    case shuffleList
    case shuffleDict
    case shuffleLetters
    case sortList
    case sortDict
    case groupList
    case groupDict
    case countUp
    case countDown
    case tossCoin
    case rollDice
    case drawCard
    case pickDayOfWeek
    case pickMonth
    case generateUUIDv4
    case generateUUIDv7
    case generateNumberSequence
    case generatePassphrase
    case chartBar
    case chartPie
    case chartLine
    case chartScatter
    case formatJSON
    case base64Encode
    case base64Decode
    case urlEncode
    case urlDecode
    case moreWordlistEnglish
    case moreWordlistJapanese
    case moreCountries
    case moreAttributions

    private static let routeMap: [String: ViewPath] = [
        "generate/number": .pickNumber, "pick/number": .pickNumber,
        "generate/number-sequence": .generateNumberSequence, "generate/sequence": .generateNumberSequence,
        "generate/letter": .pickLetter, "pick/letter": .pickLetter,
        "generate/word": .word, "pick/word": .word,
        "generate/emoji": .pickEmoji, "pick/emoji": .pickEmoji,
        "generate/lorem-ipsum": .generateLoremIpsum, "generate/lorem": .generateLoremIpsum,
        "select/word": .selectWordFromText, "select/word-from-text": .selectWordFromText,
        "shuffle/letters": .shuffleLetters, "generate/anagram": .shuffleLetters,
        "generate/date": .pickDate, "pick/date": .pickDate,
        "generate/month": .pickMonth, "pick/month": .pickMonth,
        "generate/day-of-week": .pickDayOfWeek, "pick/day-of-week": .pickDayOfWeek,
        "generate/weekday": .pickDayOfWeek,
        "generate/time": .pickTime, "pick/time": .pickTime,
        "list/select": .selectItemFromList, "select/item": .selectItemFromList,
        "list/select-multiple": .selectGroupFromList, "list/select-group": .selectGroupFromList,
        "select/group": .selectGroupFromList,
        "list/order": .shuffleList,
        "list/shuffle": .shuffleList, "shuffle/list": .shuffleList,
        "list/sort": .sortList, "sort/list": .sortList,
        "list/group": .groupList, "group/list": .groupList,
        "dictionary/order": .shuffleDict, "dict/order": .shuffleDict,
        "dictionary/shuffle": .shuffleDict, "dict/shuffle": .shuffleDict, "shuffle/dictionary": .shuffleDict,
        "dictionary/sort": .sortDict, "dict/sort": .sortDict, "sort/dictionary": .sortDict,
        "dictionary/group": .groupDict, "dict/group": .groupDict, "group/dictionary": .groupDict,
        "generate/password": .generatePassword,
        "generate/passphrase": .generatePassphrase,
        "chart/bar": .chartBar, "generate/bar-chart": .chartBar,
        "chart/pie": .chartPie, "generate/pie-chart": .chartPie,
        "chart/line": .chartLine, "generate/line-chart": .chartLine,
        "chart/scatter": .chartScatter, "generate/scatter-chart": .chartScatter,
        "flip/coin": .tossCoin, "toss/coin": .tossCoin, "coin": .tossCoin,
        "roll/dice": .rollDice, "dice": .rollDice,
        "draw/card": .drawCard, "draw/cards": .drawCard, "card": .drawCard,
        "count": .countUp, "counter": .countUp,
        "count/up": .countUp,
        "count/down": .countDown,
        "generate/country": .pickCountry, "pick/country": .pickCountry,
        "generate/coordinate": .generateCoordinate, "generate/coordinates": .generateCoordinate,
        "generate/color": .generateColor,
        "generate/uuid": .generateUUIDv4, "generate/uuid-v4": .generateUUIDv4, "generate/uuidv4": .generateUUIDv4,
        "generate/uuid-v7": .generateUUIDv7, "generate/uuidv7": .generateUUIDv7,
        "base64": .base64Encode,
        "base64/encode": .base64Encode,
        "base64/decode": .base64Decode,
        "url": .urlEncode,
        "url/encode": .urlEncode,
        "url/decode": .urlDecode,
        "format/json": .formatJSON, "json/format": .formatJSON
    ]

    init?(url: URL) {
        guard url.scheme?.lowercased() == "randomly" else { return nil }
        var segments: [String] = []
        if let host = url.host?.lowercased(), !host.isEmpty {
            segments.append(host)
        }
        let pathParts = url.pathComponents
            .filter { $0 != "/" && !$0.isEmpty }
            .map { $0.lowercased() }
        segments.append(contentsOf: pathParts)
        guard let matched = Self.routeMap[segments.joined(separator: "/")] else { return nil }
        self = matched
    }
}
