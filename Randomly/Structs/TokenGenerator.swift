//
//  TokenGenerator.swift
//  Random
//

import Foundation
import Security

enum TokenGenerator {

    private static let nanoIDAlphabet = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-")
    private static let crockfordBase32 = Array("0123456789ABCDEFGHJKMNPQRSTVWXYZ")

    static func randomBytes(count: Int) -> [UInt8] {
        guard count > 0 else { return [] }
        var bytes = [UInt8](repeating: 0, count: count)
        let status = SecRandomCopyBytes(kSecRandomDefault, count, &bytes)
        if status != errSecSuccess {
            for index in 0..<count {
                bytes[index] = UInt8.random(in: 0...255)
            }
        }
        return bytes
    }

    static func hex(byteCount: Int, uppercase: Bool = false) -> String {
        let format = uppercase ? "%02X" : "%02x"
        return randomBytes(count: byteCount).map { String(format: format, $0) }.joined()
    }

    static func base64(byteCount: Int, urlSafe: Bool = false) -> String {
        let encoded = Data(randomBytes(count: byteCount)).base64EncodedString()
        guard urlSafe else { return encoded }
        return encoded
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    static func nanoID(length: Int = 21) -> String {
        guard length > 0 else { return "" }
        let bytes = randomBytes(count: length)
        var result = ""
        result.reserveCapacity(length)
        // Alphabet has 64 characters, so masking with 0x3F is uniform without rejection.
        for byte in bytes {
            result.append(nanoIDAlphabet[Int(byte & 0x3F)])
        }
        return result
    }

    static func ulid(date: Date = Date()) -> String {
        let timestampMs = UInt64(max(0, date.timeIntervalSince1970 * 1000))
        var timeChars = [Character](repeating: "0", count: 10)
        var remaining = timestampMs
        for index in stride(from: 9, through: 0, by: -1) {
            timeChars[index] = crockfordBase32[Int(remaining & 0x1F)]
            remaining >>= 5
        }

        let randBytes = randomBytes(count: 10)
        var randChars: [Character] = []
        randChars.reserveCapacity(16)
        // Pack 80 random bits into 16 5-bit Base32 symbols.
        var bitBuffer: UInt32 = 0
        var bitsInBuffer = 0
        for byte in randBytes {
            bitBuffer = (bitBuffer << 8) | UInt32(byte)
            bitsInBuffer += 8
            while bitsInBuffer >= 5 {
                bitsInBuffer -= 5
                let symbolIndex = Int((bitBuffer >> bitsInBuffer) & 0x1F)
                randChars.append(crockfordBase32[symbolIndex])
            }
        }

        return String(timeChars) + String(randChars)
    }
}
