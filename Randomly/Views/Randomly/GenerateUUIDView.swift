import Foundation
import SwiftUI

struct GenerateUUIDView: View {

    enum UUIDVersion: String, CaseIterable {
        case version4 = "Generate.UUID.Version.v4"
        case version7 = "Generate.UUID.Version.v7"
    }

    @State var version: UUIDVersion
    @State var generatedUUID: String = ""
    @State private var history: [ResultHistoryItem] = []

    init(version: UUIDVersion = .version4) {
        self._version = State(initialValue: version)
    }

    var body: some View {
        Text(generatedUUID)
            .font(.system(size: 32, weight: .heavy, design: .monospaced))
            .multilineTextAlignment(.center)
            .lineLimit(1...4)
            .minimumScaleFactor(0.45)
            .textSelection(.enabled)
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .contentTransition(.numericText())
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .tapToCopy(generatedUUID)
        .task {
            regenerate()
        }
        .onChange(of: version) {
            regenerate()
        }
        .randomlyNavigation(title: "Generate.UUID.ViewTitle")
        .resultHistory($history) { item in
            animateChange {
                generatedUUID = item.value
            }
        }
        .toolBottomSheet(
            text: "Shared.Generate",
            icon: "sparkles",
            action: regenerate,
            copyValue: generatedUUID
        ) {
            Picker("Generate.UUID.Version", selection: $version) {
                ForEach(UUIDVersion.allCases, id: \.self) { item in
                    Text(LocalizedStringKey(item.rawValue)).tag(item)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    func regenerate() {
        animateChange {
            switch version {
            case .version4:
                generatedUUID = UUID().uuidString
            case .version7:
                generatedUUID = Self.generateUUIDv7()
            }
        }
        history.record(generatedUUID)
    }

    static func generateUUIDv7() -> String {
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
        return uuid.uppercased()
    }
}
