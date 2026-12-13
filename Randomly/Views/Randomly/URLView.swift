import SwiftUI

struct URLView: View {

    enum Mode: String, CaseIterable {
        case encode = "Developer.Encode"
        case decode = "Developer.Decode"
    }

    @State var mode: Mode
    @State var inputText: String = ""
    @State var result: String = ""

    init(mode: Mode = .encode) {
        self._mode = State(initialValue: mode)
    }

    var body: some View {
        PasteToolView(
            placeholder: mode == .encode
                ? "Developer.URLEncode.Placeholder"
                : "Developer.URLDecode.Placeholder",
            inputText: $inputText,
            result: $result
        )
        .onChange(of: mode) {
            result = ""
        }
        .randomlyNavigation(title: "Developer.URL.ViewTitle")
        .toolBottomSheet(
            text: mode == .encode ? "Developer.Encode" : "Developer.Decode",
            icon: "link",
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
            Picker("Developer.URL.Mode", selection: $mode) {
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
        animateChange {
            result = inputText.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? inputText
        }
    }

    func decode() {
        animateChange {
            result = inputText.removingPercentEncoding ?? inputText
        }
    }
}
