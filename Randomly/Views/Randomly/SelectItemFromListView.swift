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
                        Button(.sharedCopy, systemImage: "doc.on.doc") {
                            UIPasteboard.general.string = selectedItem!.value
                        }
                        .disabled(selectedItem == nil)
                    }
                    ToolbarItemGroup(placement: .bottomBar) {
                        Button(.sharedSelect, systemImage: "lasso.sparkles") {
                            selectedItem = items.randomElement()!
                            scrollView.scrollTo(selectedItem!, anchor: .center)
                        }
                        .buttonStyle(.glassProminent)
                        .disabled(items.count == 0)
                    }
                }
            }
        }
        .navigationTitle("Select.ItemFromList.ViewTitle")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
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
