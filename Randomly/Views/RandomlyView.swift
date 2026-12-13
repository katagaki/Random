//
//  RandomlyView.swift
//  Random
//
//  Created by シンジャスティン on 2023/08/26.
//

import SwiftUI

struct RandomlyView: View {

    @EnvironmentObject var navigationManager: NavigationManager
    @StateObject private var toolUsageStore = ToolUsageStore()
    @State var showingMoreSheet = false
    @State private var searchText = ""

    let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    private var isSearching: Bool {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var searchResults: [ToolItem] {
        ToolCatalog.search(searchText)
    }

    var body: some View {
        NavigationStack(path: $navigationManager.randomlyTabPath) {
            contentView
                .background(Color(.systemGroupedBackground))
                .searchable(text: $searchText, prompt: Text("Home.Search.Prompt"))
                .navigationDestination(
                    for: ViewPath.self,
                    destination: { Self.destination(for: $0) }
                )
                .navigationTitle("View.Randomly")
                .toolbarTitleDisplayMode(.inlineLarge)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            showingMoreSheet = true
                        } label: {
                            Image(systemName: "ellipsis")
                        }
                    }
                }
                .sheet(isPresented: $showingMoreSheet) {
                    moreSheet
                }
                .onChange(of: navigationManager.randomlyTabPath) { oldPath, newPath in
                    if let latest = newPath.last, latest != oldPath.last {
                        toolUsageStore.recordRecent(latest)
                    }
                }
        }
    }

    @ViewBuilder
    private var contentView: some View {
        if isSearching {
            searchResultsView
        } else {
            catalogView
        }
    }

    private var catalogView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28.0) {
                if !toolUsageStore.favoriteTools.isEmpty {
                    toolGridSection(
                        header: "Home.Favorites",
                        tools: toolUsageStore.favoriteTools
                    )
                }

                if !toolUsageStore.recentTools.isEmpty {
                    recentsSection
                }

                ForEach(ToolCatalog.categories) { category in
                    toolGridSection(
                        header: category.title,
                        tools: category.tools
                    )
                }
            }
            .padding(.vertical)
        }
    }

    @ViewBuilder
    private var searchResultsView: some View {
        let results = searchResults
        if results.isEmpty {
            ContentUnavailableView {
                Label("Home.Search.Empty.Title", systemImage: "magnifyingglass")
            } description: {
                Text("Home.Search.Empty.Description")
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(results) { tool in
                        toolCard(for: tool)
                    }
                }
                .padding()
            }
        }
    }

    private var recentsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                ListSectionHeader(text: "Home.Recents")
                    .font(.body)
                Spacer()
                Button("Home.Recents.Clear") {
                    withAnimation {
                        toolUsageStore.clearRecents()
                    }
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }
            .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(toolUsageStore.recentTools) { tool in
                        recentChip(for: tool)
                    }
                }
                .padding(.horizontal)
            }
        }
    }

    private func toolGridSection(header: LocalizedStringKey, tools: [ToolItem]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ListSectionHeader(text: header)
                .font(.body)
                .padding(.horizontal)

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(tools) { tool in
                    toolCard(for: tool)
                }
            }
            .padding(.horizontal)
        }
    }

    private func toolCard(for tool: ToolItem) -> some View {
        GridCardView(
            tool: tool,
            isFavorite: toolUsageStore.isFavorite(tool.destination),
            onToggleFavorite: {
                withAnimation {
                    toolUsageStore.toggleFavorite(tool.destination)
                }
            }
        )
    }

    private func recentChip(for tool: ToolItem) -> some View {
        let isFavorite = toolUsageStore.isFavorite(tool.destination)
        return NavigationLink(value: tool.destination) {
            HStack(spacing: 8) {
                Image(systemName: tool.icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 16, height: 16)
                    .foregroundStyle(
                        tool.iconGradient.map(AnyShapeStyle.init)
                            ?? AnyShapeStyle(tool.iconColor ?? .primary)
                    )
                Text(tool.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(1)
                    .foregroundStyle(.primary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .contentShape(.contextMenuPreview, Capsule())
        .contextMenu {
            Button {
                withAnimation {
                    toolUsageStore.toggleFavorite(tool.destination)
                }
            } label: {
                Label(
                    isFavorite ? "Home.Favorites.Unpin" : "Home.Favorites.Pin",
                    systemImage: isFavorite ? "pin.slash" : "pin"
                )
            }
        }
    }
}
