//
//  GeneratePassphraseView.swift
//  Random
//
//  Created by Claude on 2026/04/01.
//

import SwiftUI

struct GeneratePassphraseView: View {

    @State var passphrase: String = ""
    @State var wordCount: Float = 4
    @State var separator: String = "-"
    @State var words: [String] = []
    @State private var history: [ResultHistoryItem] = []

    var body: some View {
        ScrollView(.horizontal) {
            Text(passphrase)
                .font(.system(size: 30, weight: .heavy, design: .monospaced))
                .lineLimit(1)
                .textSelection(.enabled)
                .padding()
                .contentTransition(.numericText())
        }
        .scrollIndicators(.hidden)
        .tapToCopy(passphrase)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task {
            loadWords()
            regenerate()
        }
        .randomlyNavigation(title: "Generate.Passphrase.ViewTitle")
        .resultHistory($history) { item in
            animateChange {
                passphrase = item.value
            }
        }
        .toolBottomSheet(
            text: "Shared.Generate",
            icon: "sparkles",
            action: regenerate,
            disabled: words.isEmpty,
            copyValue: passphrase
        ) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Generate.Passphrase.WordCount.\(String(Int(wordCount)))")
                    .font(.subheadline.weight(.medium))
                Slider(value: $wordCount, in: 2...8, step: 1)
            }
            HStack(spacing: 10) {
                Text("Generate.Passphrase.Separator")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                Spacer()
                TextField("-", text: $separator)
                    .font(.body.weight(.semibold).monospaced())
                    .multilineTextAlignment(.center)
                    .frame(width: 60)
                    .padding(.vertical, 6)
                    .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
            }
        }
    }

    func loadWords() {
        guard let path = Bundle.main.path(forResource: "Wordlist-EN", ofType: "txt") else { return }
        do {
            let content = try String(contentsOfFile: path, encoding: .utf8)
            words = content.components(separatedBy: .newlines)
                .filter { $0.count >= 3 && $0.count <= 8 }
        } catch { }
    }

    func regenerate() {
        guard !words.isEmpty else { return }
        animateChange {
            let selected = (0..<Int(wordCount)).compactMap { _ in words.randomElement() }
            passphrase = selected.joined(separator: separator)
        }
        history.record(passphrase)
    }
}
