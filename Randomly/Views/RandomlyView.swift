//
//  RandomlyView.swift
//  Random
//
//  Created by シンジャスティン on 2023/08/26.
//

import SwiftUI

struct RandomlyView: View {

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @EnvironmentObject var navigationManager: NavigationManager
    @StateObject private var toolUsageStore = ToolUsageStore()
    @State var showingMoreSheet = false
    @State private var searchText = ""
    @State private var isSearchPresented = false
    @State private var columnVisibility: NavigationSplitViewVisibility = .all

    private var isRegularWidth: Bool {
        horizontalSizeClass == .regular
    }

    private var columns: [GridItem] {
        if isRegularWidth {
            [GridItem(.adaptive(minimum: 165), spacing: 12)]
        } else {
            [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12)
            ]
        }
    }

    private var hasSearchQuery: Bool {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var searchResults: [ToolItem] {
        ToolCatalog.search(searchText)
    }

    private var selectedCanonicalPath: ViewPath? {
        navigationManager.randomlyTabPath.last.map { ToolCatalog.canonicalPath(for: $0) }
    }

    var body: some View {
        Group {
            if isRegularWidth {
                regularSplitView
            } else {
                compactStackView
            }
        }
        .sheet(isPresented: $showingMoreSheet) {
            moreSheet
        }
        .onChange(of: navigationManager.randomlyTabPath) { oldPath, newPath in
            if let latest = newPath.last, latest != oldPath.last {
                toolUsageStore.recordRecent(latest)
                if hasSearchQuery {
                    toolUsageStore.recordSearch(searchText)
                }
            }
        }
    }

    private var compactStackView: some View {
        NavigationStack(path: $navigationManager.randomlyTabPath) {
            catalogRootView
                .navigationDestination(
                    for: ViewPath.self,
                    destination: { Self.destination(for: $0) }
                )
        }
    }

    private var regularSplitView: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            catalogRootView
                .navigationSplitViewColumnWidth(min: 320, ideal: 380, max: 520)
        } detail: {
            NavigationStack {
                if let selected = navigationManager.randomlyTabPath.last {
                    Self.destination(for: selected)
                        .id(selected)
                } else {
                    ContentUnavailableView {
                        Label("Home.Split.Empty.Title", systemImage: "square.grid.2x2")
                    } description: {
                        Text("Home.Split.Empty.Description")
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(.systemGroupedBackground))
                }
            }
        }
        .navigationSplitViewStyle(.balanced)
    }

    private var catalogRootView: some View {
        contentView
            .background(Color(.systemGroupedBackground))
            .searchable(
                text: $searchText,
                isPresented: $isSearchPresented,
                prompt: Text("Home.Search.Prompt")
            )
            .onSubmit(of: .search) {
                toolUsageStore.recordSearch(searchText)
            }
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
    }

    @ViewBuilder
    private var contentView: some View {
        if hasSearchQuery {
            searchResultsView
        } else if isSearchPresented {
            searchLandingView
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
}

private extension RandomlyView {

    @ViewBuilder
    var searchLandingView: some View {
        if toolUsageStore.recentSearches.isEmpty && toolUsageStore.recentTools.isEmpty {
            catalogView
        } else {
            ScrollView {
                VStack(alignment: .leading, spacing: 28.0) {
                    if !toolUsageStore.recentSearches.isEmpty {
                        previousSearchesSection
                    }

                    if !toolUsageStore.recentTools.isEmpty {
                        recentsSection
                    }
                }
                .padding(.vertical)
            }
        }
    }

    @ViewBuilder
    var searchResultsView: some View {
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

    var previousSearchesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                ListSectionHeader(text: "Home.Search.Previous")
                    .font(.body)
                Spacer()
                Button("Home.Recents.Clear") {
                    withAnimation {
                        toolUsageStore.clearSearches()
                    }
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }
            .padding(.horizontal)

            VStack(spacing: 0) {
                ForEach(Array(toolUsageStore.recentSearches.enumerated()), id: \.element) { index, query in
                    HStack(spacing: 12) {
                        Button {
                            searchText = query
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "clock.arrow.circlepath")
                                    .foregroundStyle(.secondary)
                                Text(query)
                                    .font(.subheadline)
                                    .foregroundStyle(.primary)
                                    .lineLimit(1)
                                Spacer()
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        Button {
                            withAnimation {
                                toolUsageStore.removeSearch(query)
                            }
                        } label: {
                            Image(systemName: "xmark")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                                .padding(4)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)

                    if index < toolUsageStore.recentSearches.count - 1 {
                        Divider()
                            .padding(.leading, 42)
                    }
                }
            }
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .padding(.horizontal)
        }
    }

    var recentsSection: some View {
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

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(toolUsageStore.recentTools) { tool in
                    toolCard(for: tool)
                }
            }
            .padding(.horizontal)
        }
    }

    func toolGridSection(header: LocalizedStringKey, tools: [ToolItem]) -> some View {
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

    func toolCard(for tool: ToolItem) -> some View {
        GridCardView(
            tool: tool,
            isFavorite: toolUsageStore.isFavorite(tool.destination),
            isSelected: isRegularWidth && selectedCanonicalPath == tool.destination,
            onToggleFavorite: {
                withAnimation {
                    toolUsageStore.toggleFavorite(tool.destination)
                }
            },
            onSelect: isRegularWidth ? {
                navigationManager.randomlyTabPath = [tool.destination]
            } : nil
        )
    }
}
