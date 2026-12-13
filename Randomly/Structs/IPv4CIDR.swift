//
//  IPv4CIDR.swift
//  Random
//

import Foundation

struct IPv4Address: Hashable {
    let rawValue: UInt32

    init(_ rawValue: UInt32) {
        self.rawValue = rawValue
    }

    init?(_ string: String) {
        let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
        let parts = trimmed.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 4 else { return nil }
        var value: UInt32 = 0
        for part in parts {
            guard !part.isEmpty,
                  part.allSatisfy(\.isASCII),
                  let octet = UInt32(part),
                  octet <= 255 else {
                return nil
            }
            if part.count > 1 && part.first == "0" {
                return nil
            }
            value = (value << 8) | octet
        }
        self.rawValue = value
    }

    var formatted: String {
        let octets = [
            (rawValue >> 24) & 0xFF,
            (rawValue >> 16) & 0xFF,
            (rawValue >> 8) & 0xFF,
            rawValue & 0xFF
        ]
        return octets.map(String.init).joined(separator: ".")
    }

    var binaryFormatted: String {
        let octets = [
            (rawValue >> 24) & 0xFF,
            (rawValue >> 16) & 0xFF,
            (rawValue >> 8) & 0xFF,
            rawValue & 0xFF
        ]
        return octets.map { octet in
            let bin = String(octet, radix: 2)
            return String(repeating: "0", count: max(0, 8 - bin.count)) + bin
        }.joined(separator: ".")
    }
}

struct IPv4CIDR: Equatable {
    let address: IPv4Address
    let prefixLength: Int

    init?(cidr: String) {
        let trimmed = cidr.trimmingCharacters(in: .whitespacesAndNewlines)
        let parts = trimmed.split(separator: "/", omittingEmptySubsequences: false)
        guard parts.count == 2,
              let address = IPv4Address(String(parts[0])),
              let prefix = Int(parts[1]),
              (0...32).contains(prefix) else {
            return nil
        }
        self.address = address
        self.prefixLength = prefix
    }

    init?(address: IPv4Address, prefixLength: Int) {
        guard (0...32).contains(prefixLength) else { return nil }
        self.address = address
        self.prefixLength = prefixLength
    }

    var subnetMask: IPv4Address {
        if prefixLength == 0 {
            return IPv4Address(0)
        }
        let mask: UInt32 = ~UInt32(0) << (32 - prefixLength)
        return IPv4Address(mask)
    }

    var wildcardMask: IPv4Address {
        IPv4Address(~subnetMask.rawValue)
    }

    var networkAddress: IPv4Address {
        IPv4Address(address.rawValue & subnetMask.rawValue)
    }

    var broadcastAddress: IPv4Address {
        IPv4Address(networkAddress.rawValue | wildcardMask.rawValue)
    }

    var totalAddresses: UInt64 {
        UInt64(1) << UInt64(32 - prefixLength)
    }

    var usableHostCount: UInt64 {
        switch prefixLength {
        case 32:
            return 1
        case 31:
            return 2
        default:
            return totalAddresses - 2
        }
    }

    var firstUsableAddress: IPv4Address {
        switch prefixLength {
        case 31, 32:
            return networkAddress
        default:
            return IPv4Address(networkAddress.rawValue &+ 1)
        }
    }

    var lastUsableAddress: IPv4Address {
        switch prefixLength {
        case 31, 32:
            return broadcastAddress
        default:
            return IPv4Address(broadcastAddress.rawValue &- 1)
        }
    }

    var usableRangeFormatted: String {
        if prefixLength == 32 {
            return firstUsableAddress.formatted
        }
        return "\(firstUsableAddress.formatted) – \(lastUsableAddress.formatted)"
    }

    var normalizedCIDR: String {
        "\(networkAddress.formatted)/\(prefixLength)"
    }

    var addressTypeKey: String {
        let raw = networkAddress.rawValue
        let firstOctet = (raw >> 24) & 0xFF
        let secondOctet = (raw >> 16) & 0xFF

        if firstOctet == 10 ||
            (firstOctet == 172 && (16...31).contains(secondOctet)) ||
            (firstOctet == 192 && secondOctet == 168) {
            return "Networking.CIDR.Type.Private"
        }
        if firstOctet == 127 {
            return "Networking.CIDR.Type.Loopback"
        }
        if firstOctet == 169 && secondOctet == 254 {
            return "Networking.CIDR.Type.LinkLocal"
        }
        if firstOctet == 100 && (64...127).contains(secondOctet) {
            return "Networking.CIDR.Type.CGNAT"
        }
        if (224...239).contains(firstOctet) {
            return "Networking.CIDR.Type.Multicast"
        }
        return "Networking.CIDR.Type.Public"
    }

    func summaryText() -> String {
        [
            "CIDR: \(normalizedCIDR)",
            "Network: \(networkAddress.formatted)",
            "Broadcast: \(broadcastAddress.formatted)",
            "Subnet Mask: \(subnetMask.formatted)",
            "Wildcard Mask: \(wildcardMask.formatted)",
            "Total Addresses: \(totalAddresses.formatted())",
            "Usable Hosts: \(usableHostCount.formatted())",
            "Usable Range: \(usableRangeFormatted)"
        ].joined(separator: "\n")
    }
}

struct IPv4Range: Equatable {
    let start: IPv4Address
    let end: IPv4Address
    let isCIDR: Bool
    let cidrPrefix: Int?

    var count: UInt64 {
        UInt64(end.rawValue) - UInt64(start.rawValue) + 1
    }

    func address(at index: UInt64) -> IPv4Address? {
        guard index < count else { return nil }
        return IPv4Address(UInt32(UInt64(start.rawValue) + index))
    }

    static func parse(_ input: String, usableOnly: Bool = false) -> IPv4Range? {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.contains("/") {
            guard let cidr = IPv4CIDR(cidr: trimmed) else { return nil }
            if usableOnly {
                return IPv4Range(
                    start: cidr.firstUsableAddress,
                    end: cidr.lastUsableAddress,
                    isCIDR: true,
                    cidrPrefix: cidr.prefixLength
                )
            }
            return IPv4Range(
                start: cidr.networkAddress,
                end: cidr.broadcastAddress,
                isCIDR: true,
                cidrPrefix: cidr.prefixLength
            )
        }
        if trimmed.contains("-") {
            let parts = trimmed.split(separator: "-", maxSplits: 1)
            guard parts.count == 2,
                  let startIP = IPv4Address(String(parts[0])),
                  let endIP = IPv4Address(String(parts[1])),
                  startIP.rawValue <= endIP.rawValue else {
                return nil
            }
            return IPv4Range(start: startIP, end: endIP, isCIDR: false, cidrPrefix: nil)
        }
        if let singleIP = IPv4Address(trimmed) {
            return IPv4Range(start: singleIP, end: singleIP, isCIDR: false, cidrPrefix: nil)
        }
        return nil
    }
}
