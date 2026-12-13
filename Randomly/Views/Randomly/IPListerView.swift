//
//  IPListerView.swift
//  Random
//

import SwiftUI

struct IPListerView: View {

    private static let maxExportCount: UInt64 = 65_536

    @State private var rangeInput: String = "192.168.1.0/28"
    @State private var usableOnly: Bool = false
    @State private var parsedRange: IPv4Range?
    @State private var exportText: String = ""
    @State private var errorMessage: String?

    private var exportableCount: Int {
        guard let parsedRange else { return 0 }
        return Int(min(parsedRange.count, Self.maxExportCount))
    }

    private var isTruncatedForExport: Bool {
        guard let parsedRange else { return false }
        return parsedRange.count > Self.maxExportCount
    }

    var body: some View {
        List {
            Section("Networking.IPLister.Input") {
                TextField("Networking.IPLister.Placeholder", text: $rangeInput)
                    .font(.system(.body, design: .monospaced))
                    .keyboardType(.asciiCapable)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
            }

            if let errorMessage {
                Section {
                    Text(errorMessage)
                        .font(.system(.body, design: .monospaced))
                        .foregroundStyle(.red)
                }
            } else if let range = parsedRange {
                Section {
                    ForEach(0..<exportableCount, id: \.self) { index in
                        if let address = range.address(at: UInt64(index)) {
                            Button {
                                UIPasteboard.general.string = address.formatted
                            } label: {
                                HStack {
                                    Text(address.formatted)
                                        .font(.system(.body, design: .monospaced))
                                        .foregroundStyle(.primary)
                                        .textSelection(.enabled)
                                    Spacer()
                                    Image(systemName: "doc.on.doc")
                                        .font(.caption)
                                        .foregroundStyle(.tertiary)
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                } header: {
                    Text("Networking.IPLister.Count.\(range.count.formatted())")
                } footer: {
                    if isTruncatedForExport {
                        Text("Networking.IPLister.LimitNotice.\(Self.maxExportCount.formatted())")
                    }
                }
            }
        }
        .task {
            parseRange()
        }
        .onChange(of: rangeInput) {
            parseRange()
        }
        .onChange(of: usableOnly) {
            parseRange()
        }
        .randomlyNavigation(title: "Networking.IPLister.ViewTitle")
        .toolbar {
            if parsedRange != nil && !exportText.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    ShareLink(item: exportText) {
                        Label("Networking.IPLister.Export", systemImage: "square.and.arrow.up")
                    }
                }
            }
        }
        .toolBottomSheet(
            text: "Networking.IPLister.List",
            icon: "list.bullet.rectangle",
            action: parseRange,
            disabled: rangeInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
            copyValue: exportText,
            copyDisabled: exportText.isEmpty,
            pasteAction: {
                if let string = UIPasteboard.general.string {
                    rangeInput = string.trimmingCharacters(in: .whitespacesAndNewlines)
                    parseRange()
                }
            },
            config: {
                Toggle("Networking.IPLister.UsableOnly", isOn: $usableOnly)
                    .font(.subheadline.weight(.medium))
            }
        )
    }

    private func parseRange() {
        let trimmed = rangeInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            parsedRange = nil
            exportText = ""
            errorMessage = nil
            return
        }
        if let parsed = IPv4Range.parse(trimmed, usableOnly: usableOnly) {
            parsedRange = parsed
            exportText = buildExportText(for: parsed)
            errorMessage = nil
        } else {
            parsedRange = nil
            exportText = ""
            errorMessage = NSLocalizedString("Networking.IPLister.Error", comment: "")
        }
    }

    private func buildExportText(for range: IPv4Range) -> String {
        let limit = min(range.count, Self.maxExportCount)
        var lines: [String] = []
        lines.reserveCapacity(Int(limit))
        for index in 0..<limit {
            if let address = range.address(at: index) {
                lines.append(address.formatted)
            }
        }
        return lines.joined(separator: "\n")
    }
}
