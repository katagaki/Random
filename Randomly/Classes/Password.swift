//
//  Password.swift
//  Random
//
//  Created by シンジャスティン on 2023/08/28.
//

// Adapted from the Guru project
// https://github.com/katagaki/Guru

import Foundation
import SwiftUI

class Password: ObservableObject {

    @Published var generated: String = ""
    @Published var minLength: Int = 8
    @Published var maxLength: Int = 16
    @Published var policies: [Policy] = [.containsUppercase, .containsLowercase, .containsNumbers, .containsSymbols]
    @Published var isAnimating: Bool = false

    init(forPolicies policies: [Policy],
         withMinLength lengthMin: Int,
         withMaxLength lengthMax: Int) {
        self.policies = policies
        minLength = lengthMin
        maxLength = lengthMax
        regenerate()
    }

    func regenerate() {
        regenerate(animated: false)
    }

    func regenerate(animated: Bool) {
        var newPassword: String
        repeat {
            let chars: String = characterSet(forPolicies: policies)
            let length: Int = secureRandomNumber(from: minLength, to: maxLength)
            newPassword = String((0..<length).compactMap { _ in
                chars.randomElement()
            })
        } while (!acceptability(ofPassword: newPassword))

        if animated {
            Task {
                isAnimating = true

                // Animate password being erased
                if !generated.isEmpty {
                    repeat {
                        try? await Task.sleep(for: .milliseconds(10))
                        await MainActor.run {
                            withAnimation(.default.speed(3)) {
                                generated = String(generated.prefix(generated.count - 1))
                            }
                        }
                    } while !generated.isEmpty
                }

                // Animate password being typed in
                for char in newPassword {
                    try? await Task.sleep(for: .milliseconds(30))
                    await MainActor.run {
                        withAnimation(.default.speed(2)) {
                            generated.append(char)
                        }
                    }
                }

                isAnimating = false
            }
        } else {
            generated = newPassword
        }
    }

    private func characterSet(forPolicies policies: [Policy]) -> String {
        var chars: String = ""
        for policy in policies {
            chars += policy.rawValue.shuffled()
        }
        return chars
    }

    private func characterSet(forPolicy policy: Policy, withLength length: Int) -> String {
        var finalChars: String = ""
        let validChars: String = characterSet(forPolicies: [policy])
        for _ in 0..<length {
            finalChars += String(validChars.character(in: secureRandomNumber(to: validChars.count)))
        }
        return finalChars
    }

    func acceptability(ofPassword password: String) -> Bool {
        var passwordAcceptable: Bool = true
        if password.trimmingCharacters(in: .whitespaces).count != password.count {
            return false
        } else {
            for policy in policies where
            password.rangeOfCharacter(from: CharacterSet(charactersIn: policy.rawValue)) == nil {
                passwordAcceptable = false
            }
            return passwordAcceptable
        }
    }

    func attributed(maxLineLength: Int? = nil) -> AttributedString {
        let count = generated.count
        let lineLength: Int?
        if let maxLineLength, maxLineLength > 0, count > maxLineLength {
            let lineCount = Int(ceil(Double(count) / Double(maxLineLength)))
            lineLength = Int(ceil(Double(count) / Double(lineCount)))
        } else {
            lineLength = nil
        }

        var result = AttributedString()
        for (index, char) in generated.enumerated() {
            if index > 0 {
                if let lineLength, index.isMultiple(of: lineLength) {
                    result.append(AttributedString("\n"))
                } else {
                    result.append(AttributedString("\u{2060}"))
                }
            }
            var piece = AttributedString(String(char))
            switch true {
            case char.isUppercase:
                piece.foregroundColor = .indigo
            case char.isLowercase:
                piece.foregroundColor = .blue
            case char.isNumber:
                piece.foregroundColor = .red
            default:
                piece.foregroundColor = .orange
            }
            result.append(piece)
        }
        return result
    }

    // swiftlint:disable identifier_name
    func secureRandomNumber(to: Int) -> Int {
        if to == 0 {
            return 0
        } else {
            return secureRandomNumber() % to
        }
    }
    // swiftlint:enable identifier_name

    // swiftlint:disable identifier_name
    func secureRandomNumber(from: Int, to: Int) -> Int {
        let diff = to - from
        if from == to {
            return from
        } else {
            return from + (secureRandomNumber() % diff)
        }
    }
    // swiftlint:enable identifier_name

    func secureRandomNumber() -> Int {
        let bytesCount = 4
        var random: UInt32 = 0
        var randomBytes = [UInt8](repeating: 0, count: bytesCount)
        _ = SecRandomCopyBytes(kSecRandomDefault, bytesCount, &randomBytes)
        NSData(bytes: randomBytes, length: bytesCount).getBytes(&random, length: bytesCount)
        return Int(random)
    }

    enum Policy: String {
        case containsLowercase = "abcdefghijklmnopqrstuvwxyz"
        case containsUppercase = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
        case containsNumbers = "0123456789"
        case containsSymbols = ".!-#$"
    }

}

extension String {
    func character(in index: Int) -> Character {
        if index > (Array(self).count - 1) {
            return Character(" ")
        } else {
            return Array(self)[index]
        }
    }
}
