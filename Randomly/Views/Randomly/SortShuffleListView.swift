//
//  SortShuffleListView.swift
//  Random
//
//  Created by シンジャスティン on 2023/08/27.
//

import SwiftUI

struct SortShuffleListView: View {

    @State var mode: ListOperationMode
    @State var items: [SelectItem] = []
    @State var editor = ListItemEditor()
    @FocusState var focusedField: ListFocusedField?
    @State private var isShowingClearConfirmation: Bool = false

    init(mode: ListOperationMode = .shuffle) {
        self._mode = State(initialValue: mode)
    }

    var body: some View {
        ScrollViewReader { scrollView in
            List {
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
        }
        .navigationTitle("List.Order.ViewTitle")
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
            }
        } message: {
            Text("Shared.Clear.Confirmation.Message")
        }
        .toolBottomSheet(
            text: operationButtonLabel,
            icon: operationButtonIcon,
            action: performOperation,
            disabled: items.isEmpty,
            copyDisabled: items.isEmpty,
            copyAction: {
                UIPasteboard.general.string = items.reduce(into: "", { result, item in
                    result += "\(item.value)\n"
                })
            }
        ) {
            Picker("List.Order.Mode", selection: $mode) {
                ForEach(ListOperationMode.allCases, id: \.self) { operationMode in
                    Text(LocalizedStringKey(operationMode.rawValue)).tag(operationMode)
                }
            }
            .pickerStyle(.segmented)
        }
        .persistItems(
            key: "listOrderItems",
            fallbackKeys: ["shuffleListItems", "sortListItems"],
            items: $items
        )
        .onAppear {
            if !items.isEmpty {
                focusedField = .newItemField
            }
        }
    }

    private var operationButtonLabel: LocalizedStringKey {
        switch mode {
        case .sort:
            return "Shared.Sort"
        case .shuffle:
            return "Shared.Shuffle"
        }
    }

    private var operationButtonIcon: String {
        switch mode {
        case .sort:
            return "arrow.up.and.down"
        case .shuffle:
            return "arrow.up.and.down.and.sparkles"
        }
    }

    private func performOperation() {
        switch mode {
        case .sort:
            items.sort { lhs, rhs in
                lhs.value < rhs.value
            }
        case .shuffle:
            items.shuffle()
        }
    }
}
