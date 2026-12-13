//
//  GroupListView.swift
//  Random
//
//  Created by Claude on 2026/03/31.
//

import SwiftUI

struct GroupListView: View {

    @State var items: [SelectItem] = []
    @State var groupedItems: [[SelectItem]] = []
    @State var groupCount: Float = 2
    @State var editor = ListItemEditor()
    @FocusState var focusedField: ListFocusedField?
    @State private var isShowingClearConfirmation: Bool = false

    var maxGroupCount: Float {
        max(Float(items.count), 2)
    }

    var body: some View {
        ScrollViewReader { scrollView in
            List {
                if !groupedItems.isEmpty {
                    ForEach(groupedItems.indices, id: \.self) { index in
                        Section {
                            ForEach(groupedItems[index]) { item in
                                Text(item.value)
                                    .font(.body)
                            }
                        } header: {
                            sectionHeader(index: index)
                        }
                    }
                } else {
                    ForEach(items, id: \.id) { item in
                        EditableListRow(
                            item: item,
                            editor: editor,
                            focusedField: $focusedField,
                            onDelete: {
                                if let index = items.firstIndex(where: { $0.id == item.id }) {
                                    items.remove(at: index)
                                }
                            }
                        )
                        .onSubmit {
                            editor.commitEdit(items: &items)
                        }
                    }
                    NewItemRow(editor: editor, focusedField: $focusedField) {
                        groupedItems.removeAll()
                        editor.addNewItem(items: &items)
                    }
                }
            }
            .listStyle(.plain)
            .onChange(of: items) {
                if items.count > 0 && groupedItems.isEmpty {
                    scrollView.scrollTo(items.last!.id, anchor: .bottom)
                }
                groupCount = min(groupCount, maxGroupCount)
            }
            .overlay {
                if items.count == 0 {
                    EmptyListOverlay {
                        ListItemEditor.pasteFromClipboard(items: &items)
                    }
                }
            }
            .toolBottomSheet(
                text: "Group.Action",
                icon: "rectangle.3.group",
                action: group,
                disabled: items.count < 2,
                copyDisabled: groupedItems.isEmpty,
                copyAction: copyGroups
            ) {
                HStack {
                    Text("Group.List.ViewTitle")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                    Spacer()
                    HStack(spacing: 14) {
                        Button {
                            if groupCount > 2 { groupCount -= 1 }
                        } label: {
                            Image(systemName: "minus")
                                .font(.subheadline.weight(.semibold))
                                .frame(width: 30, height: 30)
                                .background(.primary.opacity(0.08), in: Circle())
                        }
                        .buttonStyle(.plain)
                        .disabled(groupCount <= 2)
                        Text("\(Int(groupCount))")
                            .font(.body.weight(.semibold).monospacedDigit())
                            .frame(minWidth: 24)
                            .contentTransition(.numericText())
                        Button {
                            if groupCount < maxGroupCount { groupCount += 1 }
                        } label: {
                            Image(systemName: "plus")
                                .font(.subheadline.weight(.semibold))
                                .frame(width: 30, height: 30)
                                .background(.primary.opacity(0.08), in: Circle())
                        }
                        .buttonStyle(.plain)
                        .disabled(groupCount >= maxGroupCount)
                    }
                }
            }
        }
        .navigationTitle("Group.List.ViewTitle")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    isShowingClearConfirmation = true
                } label: {
                    Text("Shared.Clear")
                }
                .disabled(items.isEmpty)
            }
        }
        .confirmationDialog(
            "Shared.Clear.Confirmation.Title",
            isPresented: $isShowingClearConfirmation,
            titleVisibility: .visible
        ) {
            Button("Shared.Clear.Confirmation.Confirm", role: .destructive) {
                items.removeAll()
                groupedItems.removeAll()
            }
        } message: {
            Text("Shared.Clear.Confirmation.Message")
        }
        .persistItems(key: "groupListItems", items: $items)
        .onAppear {
            if !items.isEmpty {
                focusedField = .newItemField
            }
        }
    }

    @ViewBuilder
    func sectionHeader(index: Int) -> some View {
        Text("Group.GroupLabel.\(String(index + 1))")
            .font(.headline)
    }

    func group() {
        animateChange {
            let shuffled = items.shuffled()
            let count = Int(groupCount)
            groupedItems = (0..<count).map { index in
                shuffled.enumerated()
                    .filter { $0.offset % count == index }
                    .map(\.element)
            }
        }
    }

    func copyGroups() {
        var text = ""
        for (index, group) in groupedItems.enumerated() {
            text += "Group \(index + 1):\n"
            text += group.map(\.value).joined(separator: "\n")
            text += "\n\n"
        }
        UIPasteboard.general.string = text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
