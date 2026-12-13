//
//  GenerateColorView.swift
//  Random
//
//  Created by シンジャスティン on 2023/08/29.
//

import SwiftUI

struct GenerateColorView: View {

    private struct RGBColor {
        let red: Int
        let green: Int
        let blue: Int
    }

    @State var red: Int = 0
    @State var green: Int = 0
    @State var blue: Int = 0
    @FocusState var isTextFieldActive: Bool
    @State private var history: [ResultHistoryItem] = []
    @State private var historyColors: [String: RGBColor] = [:]
    @State private var swiftUICodeCopied: Bool = false
    @State private var swiftUICodeCopyTrigger: Int = 0
    @State private var swiftUICodeResetTask: Task<Void, Never>?

    var body: some View {
        VStack(alignment: .center, spacing: 8.0) {
            Spacer()
            VStack(alignment: .center, spacing: 4.0) {
                Color(red: Double(red) / 255,
                      green: Double(green) / 255,
                      blue: Double(blue) / 255)
                .clipShape(RoundedRectangle(cornerRadius: 8.0))
                .overlay(
                    RoundedRectangle(cornerRadius: 8.0)
                        .stroke(.primary, lineWidth: 1/3)
                        .opacity(0.3)
                )
                .frame(width: 200, height: 200)
                .padding()
                .transition(.opacity)
                HStack(alignment: .center, spacing: 2.0) {
                    Text(verbatim: "#")
                        .font(.body)
                        .bold()
                        .foregroundStyle(.secondary)
                    Text("\(hex())")
                        .font(.body)
                        .bold()
                        .textSelection(.enabled)
                }
            }
            .tapToCopy("#\(hex())")
            Spacer()
            Divider()
            HStack(alignment: .center, spacing: 8.0) {
                HStack(alignment: .center, spacing: 4.0) {
                    Text("Shared.Red")
                        .font(.body)
                        .bold()
                    TextField("", value: $red, format: .number)
                }
                HStack(alignment: .center, spacing: 4.0) {
                    Text("Shared.Green")
                        .font(.body)
                        .bold()
                    TextField("", value: $green, format: .number)
                }
                HStack(alignment: .center, spacing: 4.0) {
                    Text("Shared.Blue")
                        .font(.body)
                        .bold()
                    TextField("", value: $blue, format: .number)
                }
            }
            .textFieldStyle(.roundedBorder)
            .focused($isTextFieldActive)
            .disabled(true)
            .padding()
        }
        .task {
            regenerate()
        }
        .navigationTitle("Generate.Color.ViewTitle")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ResultHistoryButton(items: $history) { item in
                    if let rgb = historyColors[item.value] {
                        withAnimation(.default.speed(2)) {
                            red = rgb.red
                            green = rgb.green
                            blue = rgb.blue
                        }
                    }
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    UIPasteboard.general.string =
                    """
                    Color(red: \(red) / 255, green: \(green) / 255, blue: \(blue) / 255)
                    """
                    swiftUICodeCopyTrigger += 1
                    swiftUICodeCopied = true
                    swiftUICodeResetTask?.cancel()
                    swiftUICodeResetTask = Task {
                        try? await Task.sleep(for: .seconds(1.5))
                        guard !Task.isCancelled else { return }
                        swiftUICodeCopied = false
                    }
                } label: {
                    if swiftUICodeCopied {
                        Label(.sharedCopied, systemImage: "checkmark")
                            .contentTransition(.symbolEffect(.replace))
                    } else {
                        Text(.sharedCopySwiftUICode)
                    }
                }
                .sensoryFeedback(.success, trigger: swiftUICodeCopyTrigger)
            }
        }
        .actionBar(
            text: "Shared.Generate",
            icon: "sparkles",
            action: regenerate,
            disabled: .constant(false),
            copyValue: .constant("\(red), \(green), \(blue)")
        )
    }

    func regenerate() {
        withAnimation(.default.speed(2)) {
            red = (0..<255).randomElement() ?? 0
            green = (0..<255).randomElement() ?? 0
            blue = (0..<255).randomElement() ?? 0
        }
        let hexString = "#\(hex())"
        let rgbString = "\(red), \(green), \(blue)"
        historyColors[rgbString] = RGBColor(red: red, green: green, blue: blue)
        history.record(rgbString, displayText: "\(hexString)  (\(rgbString))")
    }

    func hex() -> String {
        Color(red: Double(red) / 255,
              green: Double(green) / 255,
              blue: Double(blue) / 255).toHex() ?? ""
    }
}

// Adapted from https://blog.eidinger.info/from-hex-to-color-and-back-in-swiftui
extension Color {
    func toHex() -> String? {
        let uic = UIColor(self)
        guard let components = uic.cgColor.components,
                components.count >= 3 else {
            return nil
        }

        let red = Float(components[0])
        let green = Float(components[1])
        let blue = Float(components[2])

        return String(format: "%02lX%02lX%02lX",
                      lroundf(red * 255),
                      lroundf(green * 255),
                      lroundf(blue * 255))
    }
}
