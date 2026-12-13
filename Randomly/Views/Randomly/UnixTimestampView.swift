//
//  UnixTimestampView.swift
//  Random
//

import SwiftUI

struct UnixTimestampView: View {

    enum Mode: Int, CaseIterable {
        case timestampToDate
        case dateToTimestamp
    }

    enum Unit: Int, CaseIterable {
        case seconds
        case milliseconds
    }

    @State private var mode: Mode = .timestampToDate
    @State private var unit: Unit = .seconds
    @State private var timestampInput: String = ""
    @State private var selectedDate: Date = Date()
    @State private var parsedDate: Date?
    @State private var errorMessage: String?

    private static let isoFormatterUTC: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter
    }()

    private static let isoFormatterUTCFractional: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter
    }()

    private static let isoFormatterLocal: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        formatter.timeZone = .current
        return formatter
    }()

    private static let relativeFormatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter
    }()

    private var activeDate: Date? {
        mode == .timestampToDate ? parsedDate : selectedDate
    }

    private var primaryCopyValue: String {
        guard let date = activeDate else { return "" }
        if mode == .timestampToDate {
            return formatISO8601UTC(date)
        }
        return formattedTimestamp(date)
    }

    var body: some View {
        List {
            Section {
                Picker("Developer.UnixTimestamp.Mode", selection: $mode) {
                    Text("Developer.UnixTimestamp.Mode.ToDate").tag(Mode.timestampToDate)
                    Text("Developer.UnixTimestamp.Mode.ToTimestamp").tag(Mode.dateToTimestamp)
                }
                .pickerStyle(.segmented)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
            }

            if mode == .timestampToDate {
                timestampInputSection
            } else {
                dateInputSection
            }

            if let errorMessage, mode == .timestampToDate {
                Section {
                    Text(errorMessage)
                        .font(.system(.body, design: .monospaced))
                        .foregroundStyle(.red)
                }
            } else if let date = activeDate {
                outputSection(for: date)
            }
        }
        .task {
            if timestampInput.isEmpty {
                setToNow()
            }
        }
        .onChange(of: timestampInput) {
            parseInput()
        }
        .onChange(of: unit) {
            if mode == .timestampToDate {
                parseInput()
            }
        }
        .randomlyNavigation(title: "Developer.UnixTimestamp.ViewTitle")
        .actionBar(
            text: "Developer.UnixTimestamp.Now",
            icon: "clock",
            action: setToNow,
            disabled: .constant(false),
            copyValue: .constant(primaryCopyValue),
            copyDisabled: .constant(primaryCopyValue.isEmpty),
            pasteAction: {
                if let string = UIPasteboard.general.string {
                    handlePaste(string)
                }
            }
        )
    }

    private var timestampInputSection: some View {
        Section("Developer.UnixTimestamp.Input") {
            TextField(
                "Developer.UnixTimestamp.Placeholder",
                text: $timestampInput
            )
            .font(.system(.body, design: .monospaced))
            .keyboardType(.asciiCapable)
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)

            Picker("Developer.UnixTimestamp.Unit", selection: $unit) {
                Text("Developer.UnixTimestamp.Unit.Seconds").tag(Unit.seconds)
                Text("Developer.UnixTimestamp.Unit.Milliseconds").tag(Unit.milliseconds)
            }
            .pickerStyle(.segmented)
        }
    }

    private var dateInputSection: some View {
        Section("Developer.UnixTimestamp.Date") {
            DatePicker(
                "Developer.UnixTimestamp.Date",
                selection: $selectedDate,
                displayedComponents: [.date, .hourAndMinute]
            )
            Picker("Developer.UnixTimestamp.Unit", selection: $unit) {
                Text("Developer.UnixTimestamp.Unit.Seconds").tag(Unit.seconds)
                Text("Developer.UnixTimestamp.Unit.Milliseconds").tag(Unit.milliseconds)
            }
            .pickerStyle(.segmented)
        }
    }

    @ViewBuilder
    private func outputSection(for date: Date) -> some View {
        Section("Developer.UnixTimestamp.Result") {
            CopyableValueRow(
                label: "Developer.UnixTimestamp.ISO8601UTC",
                value: formatISO8601UTC(date)
            )
            CopyableValueRow(
                label: "Developer.UnixTimestamp.ISO8601Local",
                value: Self.isoFormatterLocal.string(from: date)
            )
            CopyableValueRow(
                label: "Developer.UnixTimestamp.LocalFormatted",
                value: date.formatted(date: .long, time: .standard)
            )
            CopyableValueRow(
                label: "Developer.UnixTimestamp.Seconds",
                value: String(Int64(date.timeIntervalSince1970))
            )
            CopyableValueRow(
                label: "Developer.UnixTimestamp.Milliseconds",
                value: String(Int64((date.timeIntervalSince1970 * 1000).rounded()))
            )
            CopyableValueRow(
                label: "Developer.UnixTimestamp.Relative",
                value: Self.relativeFormatter.localizedString(for: date, relativeTo: Date())
            )
        }
    }

    private func setToNow() {
        let now = Date()
        animateChange {
            selectedDate = now
            parsedDate = now
            errorMessage = nil
            timestampInput = formattedTimestamp(now)
        }
    }

    private func handlePaste(_ raw: String) {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        if let isoDate = parseISO8601(trimmed) {
            animateChange {
                mode = .dateToTimestamp
                selectedDate = isoDate
                parsedDate = isoDate
                timestampInput = formattedTimestamp(isoDate)
                errorMessage = nil
            }
            return
        }
        mode = .timestampToDate
        if let value = Double(trimmed), abs(value) >= 100_000_000_000 {
            unit = .milliseconds
        } else if Double(trimmed) != nil {
            unit = .seconds
        }
        timestampInput = trimmed
        parseInput()
    }

    private func parseInput() {
        let trimmed = timestampInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            parsedDate = nil
            errorMessage = nil
            return
        }
        if let isoDate = parseISO8601(trimmed) {
            parsedDate = isoDate
            errorMessage = nil
            return
        }
        guard let numeric = Double(trimmed), numeric.isFinite else {
            parsedDate = nil
            errorMessage = NSLocalizedString("Developer.UnixTimestamp.Error", comment: "")
            return
        }
        let seconds = unit == .milliseconds ? numeric / 1000.0 : numeric
        parsedDate = Date(timeIntervalSince1970: seconds)
        errorMessage = nil
    }

    private func parseISO8601(_ string: String) -> Date? {
        Self.isoFormatterUTCFractional.date(from: string)
            ?? Self.isoFormatterUTC.date(from: string)
    }

    private func formatISO8601UTC(_ date: Date) -> String {
        unit == .milliseconds
            ? Self.isoFormatterUTCFractional.string(from: date)
            : Self.isoFormatterUTC.string(from: date)
    }

    private func formattedTimestamp(_ date: Date) -> String {
        switch unit {
        case .seconds:
            return String(Int64(date.timeIntervalSince1970))
        case .milliseconds:
            return String(Int64((date.timeIntervalSince1970 * 1000).rounded()))
        }
    }
}

struct CopyableValueRow: View {

    let label: LocalizedStringKey
    let value: String

    var body: some View {
        Button {
            UIPasteboard.general.string = value
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                HStack {
                    Text(value)
                        .font(.system(.body, design: .monospaced))
                        .foregroundStyle(.primary)
                        .textSelection(.enabled)
                    Spacer()
                    Image(systemName: "doc.on.doc")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
