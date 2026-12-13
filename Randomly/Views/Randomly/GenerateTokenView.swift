//
//  GenerateTokenView.swift
//  Random
//

import SwiftUI

struct GenerateTokenView: View {

    enum TokenFormat: Int, CaseIterable {
        case hex
        case base64
        case nanoID
        case ulid
    }

    @State private var format: TokenFormat = .hex
    @State private var byteLength: Double = 16
    @State private var nanoIDLength: Double = 21
    @State private var uppercaseHex: Bool = false
    @State private var urlSafeBase64: Bool = false
    @State private var generatedValue: String = ""

    var body: some View {
        ScrollView(.horizontal) {
            Text(generatedValue)
                .font(.system(size: 30, weight: .heavy, design: .monospaced))
                .lineLimit(1)
                .textSelection(.enabled)
                .padding()
                .contentTransition(.numericText())
        }
        .scrollIndicators(.hidden)
        .tapToCopy(generatedValue)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task {
            regenerate()
        }
        .onChange(of: format) {
            regenerate()
        }
        .onChange(of: uppercaseHex) {
            if format == .hex {
                regenerate()
            }
        }
        .onChange(of: urlSafeBase64) {
            if format == .base64 {
                regenerate()
            }
        }
        .randomlyNavigation(title: "Developer.Token.ViewTitle")
        .toolBottomSheet(
            text: "Shared.Generate",
            icon: "sparkles",
            action: regenerate,
            copyValue: generatedValue
        ) {
            Picker("Developer.Token.Format", selection: $format) {
                Text("Developer.Token.Format.Hex").tag(TokenFormat.hex)
                Text("Developer.Token.Format.Base64").tag(TokenFormat.base64)
                Text("Developer.Token.Format.NanoID").tag(TokenFormat.nanoID)
                Text("Developer.Token.Format.ULID").tag(TokenFormat.ulid)
            }
            .pickerStyle(.segmented)

            formatControls
        }
    }

    @ViewBuilder
    private var formatControls: some View {
        switch format {
        case .hex:
            VStack(alignment: .leading, spacing: 8.0) {
                Text("Developer.Token.Bytes.\(String(Int(byteLength)))")
                    .font(.subheadline.weight(.medium))
                Slider(value: $byteLength, in: 4...64, step: 4) { editing in
                    if !editing {
                        regenerate()
                    }
                }
                Toggle("Developer.Token.Uppercase", isOn: $uppercaseHex)
                    .font(.subheadline.weight(.medium))
            }
        case .base64:
            VStack(alignment: .leading, spacing: 8.0) {
                Text("Developer.Token.Bytes.\(String(Int(byteLength)))")
                    .font(.subheadline.weight(.medium))
                Slider(value: $byteLength, in: 4...64, step: 4) { editing in
                    if !editing {
                        regenerate()
                    }
                }
                Toggle("Developer.Token.URLSafe", isOn: $urlSafeBase64)
                    .font(.subheadline.weight(.medium))
            }
        case .nanoID:
            VStack(alignment: .leading, spacing: 8.0) {
                Text("Developer.Token.Length.\(String(Int(nanoIDLength)))")
                    .font(.subheadline.weight(.medium))
                Slider(value: $nanoIDLength, in: 8...64, step: 1) { editing in
                    if !editing {
                        regenerate()
                    }
                }
            }
        case .ulid:
            Text("Developer.Token.ULIDDescription")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func regenerate() {
        let value: String
        switch format {
        case .hex:
            value = TokenGenerator.hex(byteCount: Int(byteLength), uppercase: uppercaseHex)
        case .base64:
            value = TokenGenerator.base64(byteCount: Int(byteLength), urlSafe: urlSafeBase64)
        case .nanoID:
            value = TokenGenerator.nanoID(length: Int(nanoIDLength))
        case .ulid:
            value = TokenGenerator.ulid()
        }
        animateChange {
            generatedValue = value
        }
    }
}
