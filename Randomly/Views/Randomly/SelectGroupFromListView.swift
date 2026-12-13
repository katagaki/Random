//
//  SelectGroupFromListView.swift
//  Random
//
//  Created by Claude on 2026/03/31.
//

import SwiftUI

struct SelectGroupFromListView: View {

    @State var items: [SelectItem] = []
    @State var selectedItems: [SelectItem] = []
    @State var groupSize: Float = 2
    @State var editor = ListItemEditor()
    @FocusState var focusedField: ListFocusedField?
    @State private var history: [ResultHistoryItem] = []
    @State private var isShowingClearConfirmation: Bool = false

    var maxGroupSize: Float {
        max(Float(items.count), 1)
    }

    var body: some View {
        ScrollViewReader { scrollView in
            List {
                ForEach(items, id: \.id) { item in
                    if editor.editingItemId == item.id {
                        TextField("", text: $editor.editingValue)
                            .font(.body)
                            .focused($focusedField, equals: .editItemField)
                            .submitLabel(.done)
                            .onSubmit {
                                editor.commitEdit(items: &items)
                            }
                    } else {
                        HStack {
                            Text(item.value)
                                .font(.body)
                            Spacer()
                            if selectedItems.contains(item) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.green)
                                    .transition(.scale.combined(with: .opacity))
                            }
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                if let index = items.firstIndex(where: { $0.id == item.id }) {
                                    items.remove(at: index)
                                }
                            } label: {
                                Label("Shared.Delete", systemImage: "trash")
                            }
                            Button {
                                editor.startEditing(item)
                                focusedField = .editItemField
                            } label: {
                                Label("Shared.Edit", systemImage: "pencil")
                            }
                            .tint(.orange)
                        }
                    }
                }
                NewItemRow(editor: editor, focusedField: $focusedField) {
                    editor.addNewItem(items: &items)
                }
            }
            .listStyle(.plain)
            .onChange(of: items) {
                if items.count > 0 {
                    scrollView.scrollTo(items.last!.id, anchor: .bottom)
                }
                groupSize = min(groupSize, maxGroupSize)
            }
            .overlay {
                if items.count == 0 {
                    EmptyListOverlay {
                        ListItemEditor.pasteFromClipboard(items: &items)
                    }
                }
            }
            .toolBottomSheet(
                text: "Shared.Select",
                icon: "lasso.sparkles",
                action: selectGroup,
                disabled: items.isEmpty,
                copyDisabled: selectedItems.isEmpty,
                copyAction: {
                    UIPasteboard.general.string = selectedItems.map(\.value).joined(separator: "\n")
                }
            ) {
                HStack {
                    Text("Select.Group.ViewTitle")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                    Spacer()
                    HStack(spacing: 14) {
                        Button {
                            if groupSize > 1 { groupSize -= 1 }
                        } label: {
                            Image(systemName: "minus")
                                .font(.subheadline.weight(.semibold))
                                .frame(width: 30, height: 30)
                                .background(.primary.opacity(0.08), in: Circle())
                        }
                        .buttonStyle(.plain)
                        .disabled(groupSize <= 1)
                        Text("\(Int(groupSize))")
                            .font(.body.weight(.semibold).monospacedDigit())
                            .frame(minWidth: 24)
                            .contentTransition(.numericText())
                        Button {
                            if groupSize < maxGroupSize { groupSize += 1 }
                        } label: {
                            Image(systemName: "plus")
                                .font(.subheadline.weight(.semibold))
                                .frame(width: 30, height: 30)
                                .background(.primary.opacity(0.08), in: Circle())
                        }
                        .buttonStyle(.plain)
                        .disabled(groupSize >= maxGroupSize)
                    }
                }
            }
        }
        .navigationTitle("Select.Group.ViewTitle")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ResultHistoryButton(items: $history)
            }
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
                selectedItems.removeAll()
            }
        } message: {
            Text("Shared.Clear.Confirmation.Message")
        }
        .persistItems(key: "selectGroupItems", items: $items)
        .onAppear {
            if !items.isEmpty {
                focusedField = .newItemField
            }
        }
    }

    func selectGroup() {
        animateChange {
            selectedItems = Array(items.shuffled().prefix(Int(groupSize)))
        }
        let joined = selectedItems.map(\.value).joined(separator: "\n")
        let display = selectedItems.map(\.value).joined(separator: ", ")
        history.record(joined, displayText: display)
    }
}
