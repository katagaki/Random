//
//  DeveloperIntents.swift
//  Intents
//
//  Created by シン・ジャスティン on 2026/12/13.
//

import AppIntents
import Foundation

// MARK: - Generate UUID v4

struct GenerateUUIDv4: AppIntent {
    static var title: LocalizedStringResource { "Intent.GenerateUUIDv4.Title" }
    static var description: IntentDescription { "Intent.GenerateUUIDv4.Description" }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        return .result(value: UUID().uuidString)
    }
}

// MARK: - Generate UUID v7

struct GenerateUUIDv7: AppIntent {
    static var title: LocalizedStringResource { "Intent.GenerateUUIDv7.Title" }
    static var description: IntentDescription { "Intent.GenerateUUIDv7.Description" }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        var bytes = [UInt8](repeating: 0, count: 16)

        let timestamp = UInt64(Date().timeIntervalSince1970 * 1000)
        bytes[0] = UInt8((timestamp >> 40) & 0xFF)
        bytes[1] = UInt8((timestamp >> 32) & 0xFF)
        bytes[2] = UInt8((timestamp >> 24) & 0xFF)
        bytes[3] = UInt8((timestamp >> 16) & 0xFF)
        bytes[4] = UInt8((timestamp >> 8) & 0xFF)
        bytes[5] = UInt8(timestamp & 0xFF)

        for index in 6..<16 {
            bytes[index] = UInt8.random(in: 0...255)
        }

        bytes[6] = (bytes[6] & 0x0F) | 0x70
        bytes[8] = (bytes[8] & 0x3F) | 0x80

        let hex = bytes.map { String(format: "%02x", $0) }.joined()
        let uuid = "\(hex.prefix(8))-\(hex.dropFirst(8).prefix(4))" +
            "-\(hex.dropFirst(12).prefix(4))-\(hex.dropFirst(16).prefix(4))" +
            "-\(hex.dropFirst(20))"
        return .result(value: uuid.uppercased())
    }
}

// MARK: - Base64 Encode

struct Base64Encode: AppIntent {
    static var title: LocalizedStringResource { "Intent.Base64Encode.Title" }
    static var description: IntentDescription { "Intent.Base64Encode.Description" }

    @Parameter(title: "Intent.Base64Encode.Text")
    var text: String

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let encoded = Data(text.utf8).base64EncodedString()
        return .result(value: encoded)
    }
}

// MARK: - Base64 Decode

struct Base64Decode: AppIntent {
    static var title: LocalizedStringResource { "Intent.Base64Decode.Title" }
    static var description: IntentDescription { "Intent.Base64Decode.Description" }

    @Parameter(title: "Intent.Base64Decode.Text")
    var text: String

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        guard let data = Data(base64Encoded: text),
              let decoded = String(data: data, encoding: .utf8) else {
            throw IntentError.invalidBase64
        }
        return .result(value: decoded)
    }
}

// MARK: - URL Encode

struct URLEncode: AppIntent {
    static var title: LocalizedStringResource { "Intent.URLEncode.Title" }
    static var description: IntentDescription { "Intent.URLEncode.Description" }

    @Parameter(title: "Intent.URLEncode.Text")
    var text: String

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let encoded = text.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? text
        return .result(value: encoded)
    }
}

// MARK: - URL Decode

struct URLDecode: AppIntent {
    static var title: LocalizedStringResource { "Intent.URLDecode.Title" }
    static var description: IntentDescription { "Intent.URLDecode.Description" }

    @Parameter(title: "Intent.URLDecode.Text")
    var text: String

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let decoded = text.removingPercentEncoding ?? text
        return .result(value: decoded)
    }
}

// MARK: - Format JSON

enum JSONIndentSize: Int, AppEnum {
    case twoSpaces = 2
    case fourSpaces = 4

    static var typeDisplayRepresentation: TypeDisplayRepresentation { "Intent.FormatJSON.IndentSize" }
    static var caseDisplayRepresentations: [JSONIndentSize: DisplayRepresentation] {
        [
            .twoSpaces: "Intent.FormatJSON.IndentSize.Two",
            .fourSpaces: "Intent.FormatJSON.IndentSize.Four"
        ]
    }
}

struct FormatJSON: AppIntent {
    static var title: LocalizedStringResource { "Intent.FormatJSON.Title" }
    static var description: IntentDescription { "Intent.FormatJSON.Description" }

    @Parameter(title: "Intent.FormatJSON.Text")
    var text: String

    @Parameter(title: "Intent.FormatJSON.IndentSize", default: .twoSpaces)
    var indentSize: JSONIndentSize

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let sanitized = text
            .replacingOccurrences(of: "\u{201C}", with: "\"")
            .replacingOccurrences(of: "\u{201D}", with: "\"")
            .replacingOccurrences(of: "\u{2018}", with: "'")
            .replacingOccurrences(of: "\u{2019}", with: "'")
        let data = Data(sanitized.utf8)

        let formatted: Data
        do {
            let json = try JSONSerialization.jsonObject(with: data)
            formatted = try JSONSerialization.data(
                withJSONObject: json,
                options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
            )
        } catch {
            throw IntentError.invalidJSON
        }

        guard var result = String(data: formatted, encoding: .utf8) else {
            throw IntentError.invalidJSON
        }
        if indentSize == .fourSpaces {
            result = result.replacingOccurrences(of: "  ", with: "    ")
        }
        return .result(value: result)
    }
}
