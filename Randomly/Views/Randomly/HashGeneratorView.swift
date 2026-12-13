//
//  HashGeneratorView.swift
//  Random
//

import CryptoKit
import SwiftUI

struct HashGeneratorView: View {

    enum Algorithm: String, CaseIterable {
        case sha256 = "SHA-256"
        case sha512 = "SHA-512"
        case md5 = "MD5"
    }

    @State private var inputText: String = ""
    @State private var result: String = ""
    @State private var algorithm: Algorithm = .sha256
    @State private var uppercase: Bool = false

    var body: some View {
        PasteToolView(
            placeholder: "Developer.HashGenerator.Placeholder",
            inputText: $inputText,
            result: $result
        ) {
            Divider()
            VStack(spacing: 12) {
                Picker("Developer.HashGenerator.Algorithm", selection: $algorithm) {
                    ForEach(Algorithm.allCases, id: \.self) { algo in
                        Text(algo.rawValue).tag(algo)
                    }
                }
                .pickerStyle(.segmented)

                Toggle("Developer.HashGenerator.Uppercase", isOn: $uppercase)
            }
            .padding()
        }
        .onChange(of: algorithm) {
            if !inputText.isEmpty {
                computeHash()
            }
        }
        .onChange(of: uppercase) {
            if !inputText.isEmpty {
                computeHash()
            }
        }
        .randomlyNavigation(title: "Developer.HashGenerator.ViewTitle")
        .actionBar(
            text: "Developer.HashGenerator.Action",
            icon: "number",
            action: computeHash,
            disabled: .constant(inputText.isEmpty),
            copyValue: .constant(result),
            copyDisabled: .constant(result.isEmpty),
            pasteAction: {
                if let string = UIPasteboard.general.string {
                    inputText = string
                    computeHash()
                }
            }
        )
    }

    private func computeHash() {
        let digest = Self.hash(inputText, algorithm: algorithm, uppercase: uppercase)
        animateChange {
            result = digest
        }
    }

    static func hash(_ input: String, algorithm: Algorithm, uppercase: Bool) -> String {
        let data = Data(input.utf8)
        let hex: String
        switch algorithm {
        case .sha256:
            hex = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
        case .sha512:
            hex = SHA512.hash(data: data).map { String(format: "%02x", $0) }.joined()
        case .md5:
            hex = Insecure.MD5.hash(data: data).map { String(format: "%02x", $0) }.joined()
        }
        return uppercase ? hex.uppercased() : hex
    }
}
