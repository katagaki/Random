//
//  ToolItem.swift
//  Random
//

import SwiftUI

struct ToolItem: Identifiable {
    let destination: ViewPath
    let titleKey: String
    let icon: String
    let iconColor: Color?
    let iconGradient: LinearGradient?
    let keywords: [String]

    var id: ViewPath { destination }
    var title: LocalizedStringKey { LocalizedStringKey(titleKey) }
    var localizedTitle: String { NSLocalizedString(titleKey, comment: "") }

    init(
        _ destination: ViewPath,
        titleKey: String,
        icon: String,
        color: Color,
        keywords: [String]
    ) {
        self.destination = destination
        self.titleKey = titleKey
        self.icon = icon
        self.iconColor = color
        self.iconGradient = nil
        self.keywords = keywords
    }

    init(
        _ destination: ViewPath,
        titleKey: String,
        icon: String,
        gradient: LinearGradient,
        keywords: [String]
    ) {
        self.destination = destination
        self.titleKey = titleKey
        self.icon = icon
        self.iconColor = nil
        self.iconGradient = gradient
        self.keywords = keywords
    }
}

struct ToolCategory: Identifiable {
    let titleKey: String
    let keywords: [String]
    let tools: [ToolItem]

    var id: String { titleKey }
    var title: LocalizedStringKey { LocalizedStringKey(titleKey) }
    var localizedTitle: String { NSLocalizedString(titleKey, comment: "") }
}
