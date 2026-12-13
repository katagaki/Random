//
//  SelectItemFromListView.swift
//  Random
//
//  Created by シンジャスティン on 2023/08/26.
//

import SwiftUI

struct SelectItemFromListView: View {

    @State var selectedItem: SelectItem?
    @State var items: [SelectItem] = []
    @State var editor = ListItemEditor()
    @FocusState var focusedField: ListFocusedField?
    @State private var selectFeedbackTrigger: Int = 0
    @State private var history: [ResultHistoryItem] = []

    var body: some View {
        VStack(alignment: .center, spacing: 8.0) {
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
                                if selectedItem == item {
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
                }
                .overlay {
                    if items.count == 0 {
                        EmptyListOverlay {
                            ListItemEditor.pasteFromClipboard(items: &items)
                        }
                    }
                }
                .toolbar {
                    ToolbarItemGroup(placement: .bottomBar) {
                        CopyToolbarButton(disabled: selectedItem == nil) {
                            if let selectedItem {
                                UIPasteboard.general.string = selectedItem.value
                            }
                        }
                    }
                    ToolbarItemGroup(placement: .bottomBar) {
                        Button(.sharedSelect, systemImage: "lasso.sparkles") {
                            let picked = items.randomElement()!
                            selectedItem = picked
                            history.record(picked.value)
                            selectFeedbackTrigger += 1
                            scrollView.scrollTo(picked, anchor: .center)
                        }
                        .buttonStyle(.glassProminent)
                        .disabled(items.count == 0)
                        .sensoryFeedback(.impact(weight: .light), trigger: selectFeedbackTrigger)
                    }
                }
            }
        }
        .navigationTitle("Select.ItemFromList.ViewTitle")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ResultHistoryButton(items: $history) { item in
                    if let match = items.first(where: { $0.value == item.value }) {
                        selectedItem = match
                    }
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    items.removeAll()
                } label: {
                    Text("Shared.Clear")
                }
            }
        }
        .onAppear {
            focusedField = .newItemField
        }
        .persistItems(key: "selectItems", items: $items)
    }
}
