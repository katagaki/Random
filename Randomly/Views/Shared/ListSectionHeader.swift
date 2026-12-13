import SwiftUI

struct ListSectionHeader: View {

    let text: LocalizedStringKey

    var body: some View {
        Text(text)
            .foregroundStyle(.primary)
            .font(.body)
            .bold()
    }
}
