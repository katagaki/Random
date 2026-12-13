//
//  PersistentListModifier.swift
//  Random
//
//  Created by Claude on 2026/03/31.
//

import SwiftUI

struct PersistentListModifier: ViewModifier {
    let key: String
    let fallbackKeys: [String]
    @Binding var items: [SelectItem]

    func body(content: Content) -> some View {
        content
            .onAppear {
                let loaded = ListStore.load(key: key)
                if !loaded.isEmpty {
                    items = loaded
                } else {
                    for fallbackKey in fallbackKeys {
                        let fallback = ListStore.load(key: fallbackKey)
                        if !fallback.isEmpty {
                            items = fallback
                            break
                        }
                    }
                }
            }
            .onChange(of: items) {
                ListStore.save(key: key, items: items)
            }
    }
}

extension View {
    func persistItems(
        key: String,
        fallbackKeys: [String] = [],
        items: Binding<[SelectItem]>
    ) -> some View {
        modifier(PersistentListModifier(key: key, fallbackKeys: fallbackKeys, items: items))
    }
}
