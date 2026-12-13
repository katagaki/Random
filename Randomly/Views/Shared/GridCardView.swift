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
    let isSelected: Bool
    let onToggleFavorite: (() -> Void)?
    let onSelect: (() -> Void)?

    @State private var isPressed = false

    init(
        destination: Destination,
        title: LocalizedStringKey,
        icon: String,
        iconColor: Color,
        isFavorite: Bool = false,
        isSelected: Bool = false,
        onToggleFavorite: (() -> Void)? = nil,
        onSelect: (() -> Void)? = nil
    ) {
        self.destination = destination
        self.title = title
        self.icon = icon
        self.iconColor = iconColor
        self.iconGradient = nil
        self.isFavorite = isFavorite
        self.isSelected = isSelected
        self.onToggleFavorite = onToggleFavorite
        self.onSelect = onSelect
    }

    init(
        destination: Destination,
        title: LocalizedStringKey,
        icon: String,
        iconGradient: LinearGradient,
        isFavorite: Bool = false,
        isSelected: Bool = false,
        onToggleFavorite: (() -> Void)? = nil,
        onSelect: (() -> Void)? = nil
    ) {
        self.destination = destination
        self.title = title
        self.icon = icon
        self.iconColor = nil
        self.iconGradient = iconGradient
        self.isFavorite = isFavorite
        self.isSelected = isSelected
        self.onToggleFavorite = onToggleFavorite
        self.onSelect = onSelect
    }

    private let cornerRadius: CGFloat = 20.0
    private let minCardHeight: CGFloat = 56.0

    var body: some View {
        let card = interactiveCard
            .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))

        if let onToggleFavorite {
            card.contextMenu {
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
            card
        }
    }

    @ViewBuilder
    private var interactiveCard: some View {
        if let onSelect {
            Button(action: onSelect) {
                cardContent
            }
            .buttonStyle(PressableCardButtonStyle(isPressed: $isPressed))
        } else {
            NavigationLink(value: destination) {
                cardContent
            }
            .buttonStyle(PressableCardButtonStyle(isPressed: $isPressed))
        }
    }

    private var cardContent: some View {
        HStack(alignment: .center, spacing: 10) {
            Image(systemName: icon)
                .resizable()
                .scaledToFit()
                .frame(width: 20.0, height: 20.0)
                .foregroundStyle(isSelected ? AnyShapeStyle(.white) : iconStyle)
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
                .multilineTextAlignment(.leading)
                .foregroundStyle(isSelected ? Color.white : Color.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 16.0)
        .padding(.vertical, 12.0)
        .frame(maxWidth: .infinity, minHeight: minCardHeight, maxHeight: .infinity, alignment: .leading)
        .background(cardBackgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }

    private var cardBackgroundColor: Color {
        if isSelected {
            return Color.accentColor
        }
        if isPressed {
            return Color(.tertiarySystemGroupedBackground)
        }
        return Color(.secondarySystemGroupedBackground)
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
        isSelected: Bool = false,
        onToggleFavorite: (() -> Void)? = nil,
        onSelect: (() -> Void)? = nil
    ) {
        self.destination = tool.destination
        self.title = tool.title
        self.icon = tool.icon
        self.iconColor = tool.iconColor
        self.iconGradient = tool.iconGradient
        self.isFavorite = isFavorite
        self.isSelected = isSelected
        self.onToggleFavorite = onToggleFavorite
        self.onSelect = onSelect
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
