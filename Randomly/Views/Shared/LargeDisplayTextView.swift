import SwiftUI

struct LargeDisplayTextView: View {
    let text: String
    let fontSize: CGFloat
    let fontDesign: Font.Design
    let tapToCopyEnabled: Bool

    init(
        _ text: String,
        fontSize: CGFloat = 120,
        fontDesign: Font.Design = .rounded,
        tapToCopy: Bool = true
    ) {
        self.text = text
        self.fontSize = fontSize
        self.fontDesign = fontDesign
        self.tapToCopyEnabled = tapToCopy
    }

    var body: some View {
        Text(text)
            .font(.system(size: fontSize, weight: .heavy, design: fontDesign))
            .lineLimit(1)
            .minimumScaleFactor(0.01)
            .textSelection(.enabled)
            .padding()
            .contentTransition(.numericText())
            .tapToCopy(text, enabled: tapToCopyEnabled)
    }
}
