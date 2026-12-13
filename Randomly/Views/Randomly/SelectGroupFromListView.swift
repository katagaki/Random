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
    @State private var selectFeedbackTrigger: Int = 0
    @State private var history: [ResultHistoryItem] = []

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
            .safeAreaInset(edge: .bottom) {
                HStack {
                    Spacer()
                    HStack(spacing: 12) {
                        Button {
                            if groupSize > 1 {
                                groupSize -= 1
                            }
                        } label: {
                            Image(systemName: "minus")
                        }
                        .disabled(groupSize <= 1)
                        Text("\(Int(groupSize))")
                            .font(.body)
                            .fontWeight(.semibold)
                            .monospacedDigit()
                            .contentTransition(.numericText())
                        Button {
                            if groupSize < maxGroupSize {
                                groupSize += 1
                            }
                        } label: {
                            Image(systemName: "plus")
                        }
                        .disabled(groupSize >= maxGroupSize)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .glassEffect(.regular.interactive(), in: .capsule)
                }
                .padding(.trailing)
                .padding(.bottom, 8)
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
                    items.removeAll()
                    selectedItems.removeAll()
                } label: {
                    Text("Shared.Clear")
                }
            }
            ToolbarItemGroup(placement: .bottomBar) {
                CopyToolbarButton(disabled: selectedItems.isEmpty) {
                    UIPasteboard.general.string = selectedItems.map(\.value).joined(separator: "\n")
                }
            }
            ToolbarItemGroup(placement: .bottomBar) {
                Button(.sharedSelect, systemImage: "lasso.sparkles") {
                    selectGroup()
                    selectFeedbackTrigger += 1
                }
                .buttonStyle(.glassProminent)
                .disabled(items.isEmpty)
                .sensoryFeedback(.impact(weight: .light), trigger: selectFeedbackTrigger)
            }
        }
        .onAppear {
            focusedField = .newItemField
        }
        .persistItems(key: "selectGroupItems", items: $items)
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
