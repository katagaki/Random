//
//  ToolCatalog.swift
//  Random
//

import SwiftUI

enum ToolCatalog {
    static let categories: [ToolCategory] = [
        numbersCategory,
        textCategory,
        dateTimeCategory,
        listCategory,
        dictionaryCategory,
        securityCategory,
        chartCategory,
        simulatorCategory,
        counterCategory,
        developerCategory,
        othersCategory
    ]

    static let allTools: [ToolItem] = categories.flatMap(\.tools)

    static let toolsByPath: [ViewPath: ToolItem] = Dictionary(
        uniqueKeysWithValues: allTools.map { ($0.destination, $0) }
    )

    static func tool(for path: ViewPath) -> ToolItem? {
        toolsByPath[path]
    }

    static func search(_ query: String) -> [ToolItem] {
        let tokens = query
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .split(whereSeparator: \.isWhitespace)
            .map(String.init)
        guard !tokens.isEmpty else { return allTools }

        var results: [ToolItem] = []
        for category in categories {
            let categoryFields = [category.localizedTitle] + category.keywords
            for tool in category.tools {
                let fields = [tool.localizedTitle] + tool.keywords + categoryFields
                let matchesAll = tokens.allSatisfy { token in
                    fields.contains { field in
                        field.range(
                            of: token,
                            options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive]
                        ) != nil
                    }
                }
                if matchesAll {
                    results.append(tool)
                }
            }
        }
        return results
    }
}

private extension ToolCatalog {
    static var rainbowGradient: LinearGradient {
        LinearGradient(
            colors: [.red, .orange, .yellow, .green, .cyan, .blue, .purple],
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    static let numbersCategory = ToolCategory(
        titleKey: "Shared.Numbers",
        keywords: ["number", "numbers", "math", "random", "数字", "数値", "乱数"],
        tools: [
            ToolItem(
                .pickNumber, titleKey: "Select.Number", icon: "number", color: .blue,
                keywords: ["number", "integer", "rng", "range", "digit", "数字", "番号", "乱数"]
            ),
            ToolItem(
                .generateNumberSequence, titleKey: "Generate.NumberSequence", icon: "list.number", color: .blue,
                keywords: ["sequence", "numbers", "series", "range", "order", "数列", "連番", "順番"]
            )
        ]
    )

    static let textCategory = ToolCategory(
        titleKey: "Shared.Text",
        keywords: ["text", "string", "words", "テキスト", "文字", "文章"],
        tools: [
            ToolItem(
                .pickLetter, titleKey: "Select.Letter", icon: "character", color: .green,
                keywords: ["letter", "alphabet", "character", "abc", "文字", "アルファベット"]
            ),
            ToolItem(
                .word, titleKey: "Generate.Word", icon: "textformat.abc", color: .green,
                keywords: ["word", "vocabulary", "dictionary", "単語", "ことば", "言葉"]
            ),
            ToolItem(
                .pickEmoji, titleKey: "Select.Emoji", icon: "face.smiling.inverse", color: .yellow,
                keywords: ["emoji", "emoticon", "smiley", "icon", "絵文字", "えもじ"]
            ),
            ToolItem(
                .generateLoremIpsum, titleKey: "Generate.LoremIpsum", icon: "text.alignleft", color: .gray,
                keywords: ["lorem", "ipsum", "placeholder", "dummy", "paragraph", "ダミーテキスト", "サンプル文"]
            ),
            ToolItem(
                .selectWordFromText, titleKey: "Select.WordFromText", icon: "doc.text", color: .gray,
                keywords: ["word", "text", "extract", "pick", "単語", "文章", "抽出"]
            ),
            ToolItem(
                .shuffleLetters, titleKey: "Shuffle.Letters", icon: "textformat.abc", color: .gray,
                keywords: ["shuffle", "anagram", "scramble", "letters", "アナグラム", "並べ替え", "文字シャッフル"]
            )
        ]
    )

    static let dateTimeCategory = ToolCategory(
        titleKey: "Shared.DateTimeTools",
        keywords: ["date", "time", "calendar", "日付", "時間", "カレンダー"],
        tools: [
            ToolItem(
                .pickDate, titleKey: "Generate.Date", icon: "calendar", color: .red,
                keywords: ["date", "day", "calendar", "year", "日付", "ひづけ", "カレンダー"]
            ),
            ToolItem(
                .pickMonth, titleKey: "Pick.Month", icon: "calendar.circle", color: .red,
                keywords: ["month", "january", "calendar", "月", "つき"]
            ),
            ToolItem(
                .pickDayOfWeek, titleKey: "Pick.DayOfWeek", icon: "calendar.day.timeline.left", color: .red,
                keywords: ["weekday", "day", "week", "monday", "曜日", "ようび"]
            ),
            ToolItem(
                .pickTime, titleKey: "Generate.Time", icon: "clock", color: .red,
                keywords: ["time", "clock", "hour", "minute", "時間", "時刻", "じかん", "とけい"]
            )
        ]
    )

    static let listCategory = ToolCategory(
        titleKey: "Shared.ListTools",
        keywords: ["list", "array", "items", "リスト", "一覧", "項目"],
        tools: [
            ToolItem(
                .selectItemFromList, titleKey: "Select.ItemFromList", icon: "checkmark.circle", color: .orange,
                keywords: ["pick", "select", "choose", "lottery", "raffle", "抽選", "くじ", "選択"]
            ),
            ToolItem(
                .selectGroupFromList, titleKey: "Select.Group", icon: "checkmark.rectangle.stack", color: .orange,
                keywords: ["select", "multiple", "subset", "pick", "複数選択", "抽選"]
            ),
            ToolItem(
                .shuffleList, titleKey: "Shuffle.List", icon: "shuffle", color: .mint,
                keywords: ["shuffle", "randomize", "order", "mix", "シャッフル", "順番", "並べ替え"]
            ),
            ToolItem(
                .sortList, titleKey: "Sort.List", icon: "arrow.up.arrow.down", color: .mint,
                keywords: ["sort", "alphabetical", "order", "ascending", "ソート", "並び替え", "整列"]
            ),
            ToolItem(
                .groupList, titleKey: "Group.List", icon: "rectangle.3.group", color: .cyan,
                keywords: ["group", "team", "split", "divide", "チーム分け", "グループ分け", "班分け"]
            )
        ]
    )

    static let dictionaryCategory = ToolCategory(
        titleKey: "Shared.Dictionaries",
        keywords: ["dictionary", "map", "key", "value", "pair", "辞書", "ペア"],
        tools: [
            ToolItem(
                .shuffleDict, titleKey: "Shuffle.Dictionary", icon: "shuffle", color: .brown,
                keywords: ["shuffle", "dictionary", "pairs", "key", "value", "辞書", "シャッフル"]
            ),
            ToolItem(
                .sortDict, titleKey: "Sort.Dictionary", icon: "arrow.up.arrow.down", color: .brown,
                keywords: ["sort", "dictionary", "pairs", "key", "value", "辞書", "ソート", "並び替え"]
            )
        ]
    )

    static let securityCategory = ToolCategory(
        titleKey: "Shared.Security",
        keywords: ["security", "auth", "credentials", "セキュリティ", "暗号"],
        tools: [
            ToolItem(
                .generatePassword, titleKey: "Generate.Password", icon: "key.fill", color: .teal,
                keywords: ["password", "secret", "key", "strong", "パスワード", "暗証番号"]
            ),
            ToolItem(
                .generatePassphrase, titleKey: "Generate.Passphrase", icon: "lock.shield", color: .teal,
                keywords: ["passphrase", "diceware", "words", "password", "パスフレーズ", "合言葉"]
            )
        ]
    )

    static let chartCategory = ToolCategory(
        titleKey: "Shared.ChartTools",
        keywords: ["chart", "graph", "data", "plot", "グラフ", "チャート", "データ"],
        tools: [
            ToolItem(
                .chartBar, titleKey: "Chart.Bar", icon: "chart.bar.fill", color: .purple,
                keywords: ["bar", "chart", "graph", "histogram", "棒グラフ", "ぼうグラフ"]
            ),
            ToolItem(
                .chartPie, titleKey: "Chart.Pie", icon: "chart.pie.fill", color: .purple,
                keywords: ["pie", "chart", "graph", "donut", "円グラフ", "えんグラフ"]
            ),
            ToolItem(
                .chartLine, titleKey: "Chart.Line", icon: "chart.xyaxis.line", color: .purple,
                keywords: ["line", "chart", "graph", "trend", "折れ線グラフ", "おれせんグラフ"]
            ),
            ToolItem(
                .chartScatter, titleKey: "Chart.Scatter", icon: "chart.dots.scatter", color: .purple,
                keywords: ["scatter", "plot", "dots", "chart", "散布図", "さんぷず"]
            )
        ]
    )

    static let simulatorCategory = ToolCategory(
        titleKey: "Shared.Simulators",
        keywords: ["simulator", "game", "tabletop", "chance", "シミュレーター", "ゲーム"],
        tools: [
            ToolItem(
                .tossCoin, titleKey: "Do.CoinFlip", icon: "centsign.circle.fill", color: .yellow,
                keywords: ["coin", "flip", "toss", "heads", "tails", "コイン", "コイントス", "表裏"]
            ),
            ToolItem(
                .rollDice, titleKey: "Do.DiceRoll", icon: "die.face.5.fill", color: .red,
                keywords: ["dice", "die", "roll", "d6", "d20", "rpg", "サイコロ", "さいころ", "ダイス"]
            ),
            ToolItem(
                .drawCard, titleKey: "Do.CardDraw", icon: "square.on.square.fill", color: .gray,
                keywords: ["card", "deck", "poker", "playing", "draw", "トランプ", "カード", "山札"]
            )
        ]
    )

    static let counterCategory = ToolCategory(
        titleKey: "Shared.Counters",
        keywords: ["counter", "tally", "score", "カウンター", "数える"],
        tools: [
            ToolItem(
                .countUp, titleKey: "Count.Up", icon: "plus.circle.fill",
                color: Locale.current.language.languageCode == .japanese ? .red : .green,
                keywords: ["count", "up", "increment", "tally", "plus", "カウントアップ", "加算"]
            ),
            ToolItem(
                .countDown, titleKey: "Count.Down", icon: "minus.circle.fill",
                color: Locale.current.language.languageCode == .japanese ? .blue : .red,
                keywords: ["count", "down", "decrement", "minus", "カウントダウン", "減算"]
            )
        ]
    )

    static let developerCategory = ToolCategory(
        titleKey: "Shared.Developer",
        keywords: ["developer", "dev", "coding", "programming", "開発者", "エンジニア", "プログラミング"],
        tools: [
            ToolItem(
                .generateUUIDv4, titleKey: "Generate.UUIDv4", icon: "number.square", color: .indigo,
                keywords: ["uuid", "uuidv4", "guid", "id", "identifier", "v4"]
            ),
            ToolItem(
                .generateUUIDv7, titleKey: "Generate.UUIDv7", icon: "number.square", color: .indigo,
                keywords: ["uuid", "uuidv7", "guid", "id", "timestamp", "v7"]
            ),
            ToolItem(
                .base64Encode, titleKey: "Developer.Base64Encode", icon: "lock", color: .blue,
                keywords: ["base64", "encode", "encoding", "エンコード", "変換"]
            ),
            ToolItem(
                .base64Decode, titleKey: "Developer.Base64Decode", icon: "lock.open", color: .blue,
                keywords: ["base64", "decode", "decoding", "デコード", "復号"]
            ),
            ToolItem(
                .urlEncode, titleKey: "Developer.URLEncode", icon: "link", color: .green,
                keywords: ["url", "uri", "percent", "encode", "escape", "エンコード"]
            ),
            ToolItem(
                .urlDecode, titleKey: "Developer.URLDecode", icon: "link.badge.plus", color: .green,
                keywords: ["url", "uri", "percent", "decode", "unescape", "デコード"]
            ),
            ToolItem(
                .formatJSON, titleKey: "Developer.FormatJSON", icon: "curlybraces", color: .yellow,
                keywords: ["json", "format", "pretty", "beautify", "minify", "整形", "フォーマット"]
            )
        ]
    )

    static let othersCategory = ToolCategory(
        titleKey: "Shared.Others",
        keywords: ["other", "misc", "その他"],
        tools: [
            ToolItem(
                .pickCountry, titleKey: "Generate.Country", icon: "globe", color: .gray,
                keywords: ["country", "nation", "flag", "world", "geography", "国", "くに", "世界"]
            ),
            ToolItem(
                .generateColor, titleKey: "Generate.Color", icon: "paintpalette.fill", gradient: rainbowGradient,
                keywords: ["color", "colour", "hex", "rgb", "hsl", "palette", "swatch", "色", "いろ", "カラー"]
            ),
            ToolItem(
                .generateCoordinate, titleKey: "Generate.Coordinate", icon: "mappin.and.ellipse", color: .red,
                keywords: ["coordinate", "location", "gps", "latitude", "longitude", "map", "座標", "緯度", "経度", "地図"]
            )
        ]
    )
}
