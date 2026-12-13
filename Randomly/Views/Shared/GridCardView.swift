//
//  GridCardView.swift
//  Random
//
//  Created by Claude on 2026/02/06.
//

import SwiftUI

struct GridCardView<Destination: Hashable>: View {
    let destination: Destination
    let title: LocalizedStringKey
    let icon: String
    let iconColor: Color?
    let iconGradient: LinearGradient?
    let isFavorite: Bool
    let onToggleFavorite: (() -> Void)?

    @State private var isPressed = false

    init(
        destination: Destination,
        title: LocalizedStringKey,
        icon: String,
        iconColor: Color,
        isFavorite: Bool = false,
        onToggleFavorite: (() -> Void)? = nil
    ) {
        self.destination = destination
        self.title = title
        self.icon = icon
        self.iconColor = iconColor
        self.iconGradient = nil
        self.isFavorite = isFavorite
        self.onToggleFavorite = onToggleFavorite
    }

    init(
        destination: Destination,
        title: LocalizedStringKey,
        icon: String,
        iconGradient: LinearGradient,
        isFavorite: Bool = false,
        onToggleFavorite: (() -> Void)? = nil
    ) {
        self.destination = destination
        self.title = title
        self.icon = icon
        self.iconColor = nil
        self.iconGradient = iconGradient
        self.isFavorite = isFavorite
        self.onToggleFavorite = onToggleFavorite
    }

    private let cornerRadius: CGFloat = 24.0
    private let padding: CGFloat = 16.0

    var body: some View {
        let link = NavigationLink(value: destination) {
            HStack(alignment: .center, spacing: 10) {
                Image(systemName: icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20.0, height: 20.0)
                    .foregroundStyle(iconStyle)
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(1)
                    .foregroundStyle(.primary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(padding)
            .background(isPressed ? Color(.tertiarySystemGroupedBackground) : Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        }
        .buttonStyle(PressableCardButtonStyle(isPressed: $isPressed))
        .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))

        if let onToggleFavorite {
            link.contextMenu {
                Button {
                    onToggleFavorite()
                } label: {
                    Label(
                        isFavorite ? "Home.Favorites.Unpin" : "Home.Favorites.Pin",
                        systemImage: isFavorite ? "pin.slash" : "pin"
                    )
                }
            }
        } else {
            link
        }
    }

    private var iconStyle: AnyShapeStyle {
        if let iconGradient {
            return AnyShapeStyle(iconGradient)
        }
        return AnyShapeStyle(iconColor ?? .primary)
    }
}

extension GridCardView where Destination == ViewPath {
    init(
        tool: ToolItem,
        isFavorite: Bool = false,
        onToggleFavorite: (() -> Void)? = nil
    ) {
        self.destination = tool.destination
        self.title = tool.title
        self.icon = tool.icon
        self.iconColor = tool.iconColor
        self.iconGradient = tool.iconGradient
        self.isFavorite = isFavorite
        self.onToggleFavorite = onToggleFavorite
    }
}

struct PressableCardButtonStyle: ButtonStyle {
    @Binding var isPressed: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .onChange(of: configuration.isPressed) { _, newValue in
                isPressed = newValue
            }
    }
}
