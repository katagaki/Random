//
//  JWTParser.swift
//  Random
//

import Foundation

struct DecodedJWT: Equatable {
    let headerJSON: String
    let payloadJSON: String
    let signature: String
    let issuedAt: Date?
    let expiresAt: Date?
    let notBefore: Date?

    var isExpired: Bool? {
        guard let expiresAt else { return nil }
        return expiresAt < Date()
    }

    var combinedJSON: String {
        """
        // Header
        \(headerJSON)

        // Payload
        \(payloadJSON)
        """
    }
}

enum JWTParseError: Error, LocalizedError {
    case invalidSegmentCount
    case invalidHeaderEncoding
    case invalidPayloadEncoding
    case invalidHeaderJSON
    case invalidPayloadJSON

    var errorDescription: String? {
        switch self {
        case .invalidSegmentCount:
            NSLocalizedString("Developer.JWTDecoder.Error.Segments", comment: "")
        case .invalidHeaderEncoding:
            NSLocalizedString("Developer.JWTDecoder.Error.HeaderEncoding", comment: "")
        case .invalidPayloadEncoding:
            NSLocalizedString("Developer.JWTDecoder.Error.PayloadEncoding", comment: "")
        case .invalidHeaderJSON:
            NSLocalizedString("Developer.JWTDecoder.Error.HeaderJSON", comment: "")
        case .invalidPayloadJSON:
            NSLocalizedString("Developer.JWTDecoder.Error.PayloadJSON", comment: "")
        }
    }
}

enum JWTParser {

    static func decode(_ token: String) throws -> DecodedJWT {
        let trimmed = token.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleaned = trimmed.hasPrefix("Bearer ")
            ? String(trimmed.dropFirst(7)).trimmingCharacters(in: .whitespacesAndNewlines)
            : trimmed
        let parts = cleaned.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 2 || parts.count == 3 else {
            throw JWTParseError.invalidSegmentCount
        }

        guard let headerData = decodeBase64URL(String(parts[0])) else {
            throw JWTParseError.invalidHeaderEncoding
        }
        guard let payloadData = decodeBase64URL(String(parts[1])) else {
            throw JWTParseError.invalidPayloadEncoding
        }

        let headerJSON = try prettyPrintJSON(headerData, error: .invalidHeaderJSON)
        let payloadObject = try parseJSONObject(payloadData, error: .invalidPayloadJSON)
        let payloadJSON = try prettyPrintObject(payloadObject, error: .invalidPayloadJSON)

        let payloadDict = payloadObject as? [String: Any]
        let issuedAt = extractDate(from: payloadDict, key: "iat")
        let expiresAt = extractDate(from: payloadDict, key: "exp")
        let notBefore = extractDate(from: payloadDict, key: "nbf")
        let signature = parts.count == 3 ? String(parts[2]) : ""

        return DecodedJWT(
            headerJSON: headerJSON,
            payloadJSON: payloadJSON,
            signature: signature,
            issuedAt: issuedAt,
            expiresAt: expiresAt,
            notBefore: notBefore
        )
    }

    private static func decodeBase64URL(_ input: String) -> Data? {
        var base64 = input
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        let remainder = base64.count % 4
        if remainder > 0 {
            base64 += String(repeating: "=", count: 4 - remainder)
        }
        return Data(base64Encoded: base64)
    }

    private static func parseJSONObject(_ data: Data, error: JWTParseError) throws -> Any {
        do {
            return try JSONSerialization.jsonObject(with: data)
        } catch {
            throw error
        }
    }

    private static func prettyPrintJSON(_ data: Data, error: JWTParseError) throws -> String {
        let object = try parseJSONObject(data, error: error)
        return try prettyPrintObject(object, error: error)
    }

    private static func prettyPrintObject(_ object: Any, error: JWTParseError) throws -> String {
        do {
            let formatted = try JSONSerialization.data(
                withJSONObject: object,
                options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
            )
            guard let string = String(data: formatted, encoding: .utf8) else {
                throw error
            }
            return string
        } catch {
            throw error
        }
    }

    private static func extractDate(from dict: [String: Any]?, key: String) -> Date? {
        guard let value = dict?[key] else { return nil }
        if let number = value as? NSNumber {
            return Date(timeIntervalSince1970: number.doubleValue)
        }
        return nil
    }
}
