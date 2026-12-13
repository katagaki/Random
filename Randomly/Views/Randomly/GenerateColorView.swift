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

    var body: some View {
        VStack(alignment: .center, spacing: 4.0) {
            Color(red: Double(red) / 255,
                  green: Double(green) / 255,
                  blue: Double(blue) / 255)
            .clipShape(RoundedRectangle(cornerRadius: 16.0, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16.0, style: .continuous)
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
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task {
            regenerate()
        }
        .navigationTitle("Generate.Color.ViewTitle")
        .navigationBarTitleDisplayMode(.inline)
        .resultHistory($history) { item in
            if let rgb = historyColors[item.value] {
                withAnimation(.default.speed(2)) {
                    red = rgb.red
                    green = rgb.green
                    blue = rgb.blue
                }
            }
        }
        .toolBottomSheet(
            text: "Shared.Generate",
            icon: "sparkles",
            action: regenerate,
            copyValue: "\(red), \(green), \(blue)"
        ) {
            HStack(spacing: 10) {
                rgbReadout("Shared.Red", value: red)
                rgbReadout("Shared.Green", value: green)
                rgbReadout("Shared.Blue", value: blue)
            }
        }
    }

    private func rgbReadout(_ title: LocalizedStringKey, value: Int) -> some View {
        HStack(spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
            Spacer(minLength: 2)
            Text("\(value)")
                .font(.body.weight(.semibold).monospacedDigit())
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .frame(maxWidth: .infinity)
        .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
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
