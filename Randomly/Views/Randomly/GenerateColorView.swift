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

    private struct HSLColor {
        let hue: Int
        let saturation: Int
        let lightness: Int
    }

    private enum CopyFormat: String, CaseIterable, Identifiable {
        case hex
        case rgb
        case hsl
        case swiftUI

        var id: String { rawValue }

        var title: LocalizedStringKey {
            switch self {
            case .hex: return "Generate.Color.Format.HEX"
            case .rgb: return "Generate.Color.Format.RGB"
            case .hsl: return "Generate.Color.Format.HSL"
            case .swiftUI: return "Generate.Color.Format.SwiftUI"
            }
        }
    }

    @State var red: Int = 0
    @State var green: Int = 0
    @State var blue: Int = 0
    @FocusState var isTextFieldActive: Bool
    @State private var history: [ResultHistoryItem] = []
    @State private var historyColors: [String: RGBColor] = [:]
    @State private var copiedFormat: CopyFormat?
    @State private var copyFeedbackTrigger: Int = 0
    @State private var copyResetTask: Task<Void, Never>?

    private var currentColor: Color {
        Color(
            red: Double(red) / 255.0,
            green: Double(green) / 255.0,
            blue: Double(blue) / 255.0
        )
    }

    private var isLightColor: Bool {
        let luminance = (0.299 * Double(red) + 0.587 * Double(green) + 0.114 * Double(blue)) / 255.0
        return luminance > 0.6
    }

    private var swatchForeground: Color {
        isLightColor ? .black : .white
    }

    private var hexString: String {
        "#\(hex())"
    }

    var body: some View {
        ScrollView(.vertical) {
            VStack(spacing: 16) {
                heroSwatch
                copyChipsGrid
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .containerRelativeFrame(.vertical)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .sensoryFeedback(.success, trigger: copyFeedbackTrigger)
        .task {
            regenerate()
        }
        .onDisappear {
            copyResetTask?.cancel()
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
            copyValue: hexString
        ) {
            HStack(spacing: 10) {
                rgbReadout("Shared.Red", value: red)
                rgbReadout("Shared.Green", value: green)
                rgbReadout("Shared.Blue", value: blue)
            }
        }
    }

    private var heroSwatch: some View {
        RoundedRectangle(cornerRadius: 28, style: .continuous)
            .fill(currentColor)
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .stroke(.primary.opacity(0.14), lineWidth: 1)
            )
            .overlay(alignment: .bottomLeading) {
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text(verbatim: "#")
                        .font(.title2.weight(.bold).monospaced())
                        .foregroundStyle(swatchForeground.opacity(0.65))
                    Text(hex())
                        .font(.system(size: 32, weight: .heavy, design: .monospaced))
                        .foregroundStyle(swatchForeground.opacity(0.95))
                        .contentTransition(.numericText())
                }
                .padding(20)
            }
            .frame(maxWidth: 360)
            .frame(height: 220)
            .shadow(color: currentColor.opacity(0.28), radius: 18, y: 10)
            .tapToCopy(hexString)
    }

    private var copyChipsGrid: some View {
        let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]
        return LazyVGrid(columns: columns, spacing: 10) {
            ForEach(CopyFormat.allCases) { format in
                copyChip(for: format)
            }
        }
        .frame(maxWidth: 360)
    }

    private func copyChip(for format: CopyFormat) -> some View {
        let isCopied = copiedFormat == format
        let value = formattedValue(for: format)
        return Button {
            copyFormat(format, value: value)
        } label: {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 4) {
                    Text(format.title)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(isCopied ? Color.accentColor : Color.secondary)
                    Spacer(minLength: 4)
                    Image(systemName: isCopied ? "checkmark" : "doc.on.doc")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(isCopied ? Color.accentColor : Color.secondary)
                        .contentTransition(.symbolEffect(.replace))
                }
                Text(value)
                    .font(.caption.weight(.medium).monospaced())
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                isCopied ? Color.accentColor.opacity(0.14) : Color.primary.opacity(0.06),
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
        }
        .buttonStyle(.plain)
    }

    private func copyFormat(_ format: CopyFormat, value: String) {
        UIPasteboard.general.string = value
        copyFeedbackTrigger += 1
        CopyToastManager.shared.show()
        withAnimation(.snappy(duration: 0.2)) {
            copiedFormat = format
        }
        copyResetTask?.cancel()
        copyResetTask = Task {
            try? await Task.sleep(for: .seconds(1.5))
            guard !Task.isCancelled else { return }
            withAnimation(.snappy(duration: 0.2)) {
                if copiedFormat == format {
                    copiedFormat = nil
                }
            }
        }
    }

    private func formattedValue(for format: CopyFormat) -> String {
        switch format {
        case .hex:
            return hexString
        case .rgb:
            return "rgb(\(red), \(green), \(blue))"
        case .hsl:
            let hsl = hslComponents
            return "hsl(\(hsl.hue), \(hsl.saturation)%, \(hsl.lightness)%)"
        case .swiftUI:
            let redStr = String(format: "%.3f", Double(red) / 255.0)
            let greenStr = String(format: "%.3f", Double(green) / 255.0)
            let blueStr = String(format: "%.3f", Double(blue) / 255.0)
            return "Color(red: \(redStr), green: \(greenStr), blue: \(blueStr))"
        }
    }

    private var hslComponents: HSLColor {
        let redNorm = Double(red) / 255.0
        let greenNorm = Double(green) / 255.0
        let blueNorm = Double(blue) / 255.0
        let maxVal = max(redNorm, greenNorm, blueNorm)
        let minVal = min(redNorm, greenNorm, blueNorm)
        let delta = maxVal - minVal
        let lightness = (maxVal + minVal) / 2.0

        var hue = 0.0
        var saturation = 0.0
        if delta > 0 {
            saturation = delta / (1.0 - abs(2.0 * lightness - 1.0))
            if maxVal == redNorm {
                hue = 60.0 * (((greenNorm - blueNorm) / delta).truncatingRemainder(dividingBy: 6.0))
            } else if maxVal == greenNorm {
                hue = 60.0 * (((blueNorm - redNorm) / delta) + 2.0)
            } else {
                hue = 60.0 * (((redNorm - greenNorm) / delta) + 4.0)
            }
            if hue < 0 { hue += 360.0 }
        }
        return HSLColor(
            hue: Int(hue.rounded()),
            saturation: Int((saturation * 100).rounded()),
            lightness: Int((lightness * 100).rounded())
        )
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
            red = Int.random(in: 0...255)
            green = Int.random(in: 0...255)
            blue = Int.random(in: 0...255)
        }
        let rgbString = "\(red), \(green), \(blue)"
        historyColors[rgbString] = RGBColor(red: red, green: green, blue: blue)
        history.record(rgbString, displayText: "\(hexString)  (\(rgbString))")
    }

    func hex() -> String {
        String(format: "%02X%02X%02X", red, green, blue)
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
