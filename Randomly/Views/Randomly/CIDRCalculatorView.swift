//
//  CIDRCalculatorView.swift
//  Random
//

import SwiftUI

struct CIDRCalculatorView: View {

    @State private var cidrInput: String = "192.168.1.0/24"
    @State private var prefixLength: Int = 24
    @State private var calculated: IPv4CIDR?
    @State private var errorMessage: String?

    var body: some View {
        List {
            Section("Networking.CIDR.Input") {
                TextField("Networking.CIDR.Placeholder", text: $cidrInput)
                    .font(.system(.body, design: .monospaced))
                    .keyboardType(.asciiCapable)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)

                Stepper(
                    value: $prefixLength,
                    in: 0...32
                ) {
                    Text("Networking.CIDR.Prefix.\(String(prefixLength))")
                        .font(.system(.body, design: .monospaced))
                }
            }

            if let errorMessage {
                Section {
                    Text(errorMessage)
                        .font(.system(.body, design: .monospaced))
                        .foregroundStyle(.red)
                }
            } else if let cidr = calculated {
                Section("Networking.CIDR.Result") {
                    CopyableValueRow(
                        label: "Networking.CIDR.Normalized",
                        value: cidr.normalizedCIDR
                    )
                    CopyableValueRow(
                        label: "Networking.CIDR.NetworkAddress",
                        value: cidr.networkAddress.formatted
                    )
                    CopyableValueRow(
                        label: "Networking.CIDR.BroadcastAddress",
                        value: cidr.broadcastAddress.formatted
                    )
                    CopyableValueRow(
                        label: "Networking.CIDR.SubnetMask",
                        value: cidr.subnetMask.formatted
                    )
                    CopyableValueRow(
                        label: "Networking.CIDR.WildcardMask",
                        value: cidr.wildcardMask.formatted
                    )
                    CopyableValueRow(
                        label: "Networking.CIDR.UsableRange",
                        value: cidr.usableRangeFormatted
                    )
                    CopyableValueRow(
                        label: "Networking.CIDR.UsableHosts",
                        value: cidr.usableHostCount.formatted()
                    )
                    CopyableValueRow(
                        label: "Networking.CIDR.TotalAddresses",
                        value: cidr.totalAddresses.formatted()
                    )
                    CopyableValueRow(
                        label: "Networking.CIDR.AddressType",
                        value: NSLocalizedString(cidr.addressTypeKey, comment: "")
                    )
                }

                Section("Networking.CIDR.Binary") {
                    CopyableValueRow(
                        label: "Networking.CIDR.NetworkAddress",
                        value: cidr.networkAddress.binaryFormatted
                    )
                    CopyableValueRow(
                        label: "Networking.CIDR.SubnetMask",
                        value: cidr.subnetMask.binaryFormatted
                    )
                }
            }
        }
        .task {
            calculate()
        }
        .onChange(of: cidrInput) {
            calculate()
        }
        .onChange(of: prefixLength) {
            updateInputPrefix()
        }
        .randomlyNavigation(title: "Networking.CIDRCalculator.ViewTitle")
        .actionBar(
            text: "Networking.CIDR.Calculate",
            icon: "network",
            action: calculate,
            disabled: .constant(cidrInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty),
            copyValue: .constant(calculated?.summaryText() ?? ""),
            copyDisabled: .constant(calculated == nil),
            pasteAction: {
                if let string = UIPasteboard.general.string {
                    cidrInput = string.trimmingCharacters(in: .whitespacesAndNewlines)
                    calculate()
                }
            }
        )
    }

    private func calculate() {
        let trimmed = cidrInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            calculated = nil
            errorMessage = nil
            return
        }
        if let parsed = IPv4CIDR(cidr: trimmed) {
            calculated = parsed
            errorMessage = nil
            if prefixLength != parsed.prefixLength {
                prefixLength = parsed.prefixLength
            }
        } else {
            calculated = nil
            errorMessage = NSLocalizedString("Networking.CIDR.Error", comment: "")
        }
    }

    private func updateInputPrefix() {
        let trimmed = cidrInput.trimmingCharacters(in: .whitespacesAndNewlines)
        let ipPart = trimmed.split(separator: "/", maxSplits: 1).first.map(String.init) ?? trimmed
        if IPv4Address(ipPart) != nil {
            let updated = "\(ipPart)/\(prefixLength)"
            if cidrInput != updated {
                cidrInput = updated
            }
        }
    }
}
