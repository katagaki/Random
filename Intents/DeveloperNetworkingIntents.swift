//
//  DeveloperIntents.swift
//  Intents
//

import AppIntents
import CryptoKit
import Foundation
import Security

// MARK: - Generate Hash

enum IntentHashAlgorithm: String, AppEnum {
    case sha256
    case sha512
    case md5

    static var typeDisplayRepresentation: TypeDisplayRepresentation { "Intent.Hash.Algorithm" }
    static var caseDisplayRepresentations: [IntentHashAlgorithm: DisplayRepresentation] {
        [
            .sha256: "Intent.Hash.Algorithm.SHA256",
            .sha512: "Intent.Hash.Algorithm.SHA512",
            .md5: "Intent.Hash.Algorithm.MD5"
        ]
    }
}

struct GenerateHash: AppIntent {
    static var title: LocalizedStringResource { "Intent.GenerateHash.Title" }
    static var description: IntentDescription { "Intent.GenerateHash.Description" }

    @Parameter(title: "Intent.GenerateHash.Text")
    var text: String

    @Parameter(title: "Intent.GenerateHash.Algorithm", default: .sha256)
    var algorithm: IntentHashAlgorithm

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let data = Data(text.utf8)
        let hex: String
        switch algorithm {
        case .sha256:
            hex = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
        case .sha512:
            hex = SHA512.hash(data: data).map { String(format: "%02x", $0) }.joined()
        case .md5:
            hex = Insecure.MD5.hash(data: data).map { String(format: "%02x", $0) }.joined()
        }
        return .result(value: hex)
    }
}

// MARK: - Generate Random Token

enum IntentTokenFormat: String, AppEnum {
    case hex
    case base64
    case nanoID
    case ulid

    static var typeDisplayRepresentation: TypeDisplayRepresentation { "Intent.Token.Format" }
    static var caseDisplayRepresentations: [IntentTokenFormat: DisplayRepresentation] {
        [
            .hex: "Intent.Token.Format.Hex",
            .base64: "Intent.Token.Format.Base64",
            .nanoID: "Intent.Token.Format.NanoID",
            .ulid: "Intent.Token.Format.ULID"
        ]
    }
}

struct GenerateRandomToken: AppIntent {
    static var title: LocalizedStringResource { "Intent.GenerateToken.Title" }
    static var description: IntentDescription { "Intent.GenerateToken.Description" }

    @Parameter(title: "Intent.GenerateToken.Format", default: .hex)
    var format: IntentTokenFormat

    @Parameter(title: "Intent.GenerateToken.Length", default: 16, inclusiveRange: (4, 64))
    var length: Int

    private static let nanoIDAlphabet = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-")
    private static let crockfordBase32 = Array("0123456789ABCDEFGHJKMNPQRSTVWXYZ")

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let result: String
        switch format {
        case .hex:
            result = Self.randomBytes(count: length).map { String(format: "%02x", $0) }.joined()
        case .base64:
            result = Data(Self.randomBytes(count: length)).base64EncodedString()
        case .nanoID:
            let bytes = Self.randomBytes(count: length)
            result = String(bytes.map { Self.nanoIDAlphabet[Int($0 & 0x3F)] })
        case .ulid:
            result = Self.generateULID()
        }
        return .result(value: result)
    }

    private static func randomBytes(count: Int) -> [UInt8] {
        var bytes = [UInt8](repeating: 0, count: count)
        if SecRandomCopyBytes(kSecRandomDefault, count, &bytes) != errSecSuccess {
            for index in 0..<count {
                bytes[index] = UInt8.random(in: 0...255)
            }
        }
        return bytes
    }

    private static func generateULID() -> String {
        let timestampMs = UInt64(max(0, Date().timeIntervalSince1970 * 1000))
        var timeChars = [Character](repeating: "0", count: 10)
        var remaining = timestampMs
        for index in stride(from: 9, through: 0, by: -1) {
            timeChars[index] = crockfordBase32[Int(remaining & 0x1F)]
            remaining >>= 5
        }
        let randBytes = randomBytes(count: 10)
        var randChars: [Character] = []
        var bitBuffer: UInt32 = 0
        var bitsInBuffer = 0
        for byte in randBytes {
            bitBuffer = (bitBuffer << 8) | UInt32(byte)
            bitsInBuffer += 8
            while bitsInBuffer >= 5 {
                bitsInBuffer -= 5
                randChars.append(crockfordBase32[Int((bitBuffer >> bitsInBuffer) & 0x1F)])
            }
        }
        return String(timeChars) + String(randChars)
    }
}

// MARK: - Convert Unix Timestamp

struct ConvertUnixTimestamp: AppIntent {
    static var title: LocalizedStringResource { "Intent.ConvertTimestamp.Title" }
    static var description: IntentDescription { "Intent.ConvertTimestamp.Description" }

    @Parameter(title: "Intent.ConvertTimestamp.Input")
    var timestamp: String?

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        formatter.timeZone = TimeZone(secondsFromGMT: 0)

        guard let input = timestamp?.trimmingCharacters(in: .whitespacesAndNewlines), !input.isEmpty else {
            return .result(value: String(Int64(Date().timeIntervalSince1970)))
        }
        if let date = formatter.date(from: input) {
            return .result(value: String(Int64(date.timeIntervalSince1970)))
        }
        guard let numeric = Double(input), numeric.isFinite else {
            throw IntentError.invalidInput
        }
        let seconds = abs(numeric) >= 100_000_000_000 ? numeric / 1000.0 : numeric
        let date = Date(timeIntervalSince1970: seconds)
        return .result(value: formatter.string(from: date))
    }
}

// MARK: - Calculate CIDR

struct CalculateCIDR: AppIntent {
    static var title: LocalizedStringResource { "Intent.CalculateCIDR.Title" }
    static var description: IntentDescription { "Intent.CalculateCIDR.Description" }

    @Parameter(title: "Intent.CalculateCIDR.CIDR", default: "192.168.1.0/24")
    var cidr: String

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let trimmed = cidr.trimmingCharacters(in: .whitespacesAndNewlines)
        let parts = trimmed.split(separator: "/", omittingEmptySubsequences: false)
        guard parts.count == 2,
              let address = Self.parseIPv4(String(parts[0])),
              let prefix = Int(parts[1]),
              (0...32).contains(prefix) else {
            throw IntentError.invalidInput
        }

        let mask: UInt32 = prefix == 0 ? 0 : (~UInt32(0) << (32 - prefix))
        let wildcard = ~mask
        let network = address & mask
        let broadcast = network | wildcard
        let total = UInt64(1) << UInt64(32 - prefix)
        let usable: UInt64 = prefix == 32 ? 1 : (prefix == 31 ? 2 : total - 2)
        let firstUsable = (prefix == 31 || prefix == 32) ? network : (network &+ 1)
        let lastUsable = (prefix == 31 || prefix == 32) ? broadcast : (broadcast &- 1)

        let summary = [
            "CIDR: \(Self.formatIPv4(network))/\(prefix)",
            "Network: \(Self.formatIPv4(network))",
            "Broadcast: \(Self.formatIPv4(broadcast))",
            "Subnet Mask: \(Self.formatIPv4(mask))",
            "Wildcard Mask: \(Self.formatIPv4(wildcard))",
            "Usable Hosts: \(usable)",
            "Usable Range: \(Self.formatIPv4(firstUsable)) – \(Self.formatIPv4(lastUsable))"
        ].joined(separator: "\n")
        return .result(value: summary)
    }

    private static func parseIPv4(_ string: String) -> UInt32? {
        let octets = string.split(separator: ".", omittingEmptySubsequences: false)
        guard octets.count == 4 else { return nil }
        var value: UInt32 = 0
        for part in octets {
            guard let octet = UInt32(part), octet <= 255 else { return nil }
            value = (value << 8) | octet
        }
        return value
    }

    private static func formatIPv4(_ value: UInt32) -> String {
        [
            (value >> 24) & 0xFF,
            (value >> 16) & 0xFF,
            (value >> 8) & 0xFF,
            value & 0xFF
        ].map(String.init).joined(separator: ".")
    }
}
