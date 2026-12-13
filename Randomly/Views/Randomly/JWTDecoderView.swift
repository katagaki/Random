//
//  JWTDecoderView.swift
//  Random
//

import SwiftUI

struct JWTDecoderView: View {

    @State private var inputText: String = ""
    @State private var decoded: DecodedJWT?
    @State private var errorMessage: String?

    var body: some View {
        VStack(alignment: .center, spacing: 0.0) {
            PlainTextEditor(
                text: $inputText,
                placeholder: "Developer.JWTDecoder.Placeholder"
            )
            .frame(maxWidth: .infinity, maxHeight: decoded != nil ? 140 : .infinity)

            if decoded != nil || errorMessage != nil {
                Divider()
                if let errorMessage {
                    Text(errorMessage)
                        .font(.system(.body, design: .monospaced))
                        .foregroundStyle(.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                } else if let decoded {
                    decodedResultList(decoded)
                }
            }
        }
        .onChange(of: inputText) {
            let trimmed = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty {
                decoded = nil
                errorMessage = nil
            } else if let parsed = try? JWTParser.decode(trimmed) {
                animateChange {
                    decoded = parsed
                    errorMessage = nil
                }
            }
        }
        .randomlyNavigation(title: "Developer.JWTDecoder.ViewTitle")
        .actionBar(
            text: "Developer.Decode",
            icon: "key.viewfinder",
            action: decodeToken,
            disabled: .constant(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty),
            copyValue: .constant(decoded?.combinedJSON ?? ""),
            copyDisabled: .constant(decoded == nil),
            pasteAction: {
                if let string = UIPasteboard.general.string {
                    inputText = string
                    decodeToken()
                }
            }
        )
    }

    @ViewBuilder
    private func decodedResultList(_ jwt: DecodedJWT) -> some View {
        List {
            if jwt.expiresAt != nil || jwt.issuedAt != nil || jwt.notBefore != nil {
                claimsSection(jwt)
            }

            Section {
                Text(jwt.headerJSON)
                    .font(.system(.footnote, design: .monospaced))
                    .textSelection(.enabled)
            } header: {
                sectionHeader("Developer.JWTDecoder.Header", copyValue: jwt.headerJSON)
            }

            Section {
                Text(jwt.payloadJSON)
                    .font(.system(.footnote, design: .monospaced))
                    .textSelection(.enabled)
            } header: {
                sectionHeader("Developer.JWTDecoder.Payload", copyValue: jwt.payloadJSON)
            }

            if !jwt.signature.isEmpty {
                Section {
                    Text(jwt.signature)
                        .font(.system(.footnote, design: .monospaced))
                        .foregroundStyle(.secondary)
                        .textSelection(.enabled)
                } header: {
                    sectionHeader("Developer.JWTDecoder.Signature", copyValue: jwt.signature)
                } footer: {
                    Text("Developer.JWTDecoder.LocalOnlyNote")
                }
            }
        }
    }

    @ViewBuilder
    private func claimsSection(_ jwt: DecodedJWT) -> some View {
        Section("Developer.JWTDecoder.Claims") {
            if let expiresAt = jwt.expiresAt {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Developer.JWTDecoder.Claim.Expires")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(expiresAt.formatted(date: .abbreviated, time: .standard))
                            .font(.system(.body, design: .monospaced))
                    }
                    Spacer()
                    if let isExpired = jwt.isExpired {
                        Text(isExpired ? "Developer.JWTDecoder.Expired" : "Developer.JWTDecoder.Valid")
                            .font(.caption.bold())
                            .foregroundStyle(isExpired ? .red : .green)
                    }
                }
            }
            if let issuedAt = jwt.issuedAt {
                CopyableValueRow(
                    label: "Developer.JWTDecoder.Claim.IssuedAt",
                    value: issuedAt.formatted(date: .abbreviated, time: .standard)
                )
            }
            if let notBefore = jwt.notBefore {
                CopyableValueRow(
                    label: "Developer.JWTDecoder.Claim.NotBefore",
                    value: notBefore.formatted(date: .abbreviated, time: .standard)
                )
            }
        }
    }

    private func sectionHeader(_ title: LocalizedStringKey, copyValue: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Button {
                UIPasteboard.general.string = copyValue
            } label: {
                Image(systemName: "doc.on.doc")
                    .font(.caption)
            }
        }
    }

    private func decodeToken() {
        do {
            let parsed = try JWTParser.decode(inputText)
            animateChange {
                decoded = parsed
                errorMessage = nil
            }
        } catch {
            animateChange {
                decoded = nil
                errorMessage = error.localizedDescription
            }
        }
    }
}
