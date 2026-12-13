import SwiftUI

struct Base64View: View {

    enum Mode: String, CaseIterable {
        case encode = "Developer.Encode"
        case decode = "Developer.Decode"
    }

    @State var mode: Mode
    @State var inputText: String = ""
    @State var result: String = ""
    @State var errorMessage: String?

    init(mode: Mode = .encode) {
        self._mode = State(initialValue: mode)
    }

    var body: some View {
        PasteToolView(
            placeholder: mode == .encode
                ? "Developer.Base64Encode.Placeholder"
                : "Developer.Base64Decode.Placeholder",
            inputText: $inputText,
            result: $result,
            errorMessage: errorMessage
        )
        .onChange(of: mode) {
            errorMessage = nil
            result = ""
        }
        .randomlyNavigation(title: "Developer.Base64.ViewTitle")
        .toolBottomSheet(
            text: mode == .encode ? "Developer.Encode" : "Developer.Decode",
            icon: mode == .encode ? "lock" : "lock.open",
            action: perform,
            disabled: inputText.isEmpty,
            copyValue: result,
            copyDisabled: result.isEmpty,
            pasteAction: {
                if let string = UIPasteboard.general.string {
                    inputText = string
                    perform()
                }
            }
        ) {
            Picker("Developer.Base64.Mode", selection: $mode) {
                ForEach(Mode.allCases, id: \.self) { item in
                    Text(LocalizedStringKey(item.rawValue)).tag(item)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    func perform() {
        switch mode {
        case .encode:
            encode()
        case .decode:
            decode()
        }
    }

    func encode() {
        errorMessage = nil
        animateChange {
            result = Data(inputText.utf8).base64EncodedString()
        }
    }

    func decode() {
        errorMessage = nil
        animateChange {
            if let data = Data(base64Encoded: inputText),
               let decoded = String(data: data, encoding: .utf8) {
                result = decoded
            } else {
                result = ""
                errorMessage = NSLocalizedString("Developer.Base64Decode.Error", comment: "")
            }
        }
    }
}
