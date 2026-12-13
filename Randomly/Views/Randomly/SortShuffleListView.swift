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
    @State private var operationFeedbackTrigger: Int = 0

    init(mode: ListOperationMode = .shuffle) {
        self._mode = State(initialValue: mode)
    }

    var body: some View {
        VStack(spacing: 0.0) {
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
            Divider()
            Picker("List.Order.Mode", selection: $mode) {
                ForEach(ListOperationMode.allCases, id: \.self) { operationMode in
                    Text(LocalizedStringKey(operationMode.rawValue)).tag(operationMode)
                }
            }
            .pickerStyle(.segmented)
            .padding()
        }
        .navigationTitle("List.Order.ViewTitle")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    items.removeAll()
                } label: {
                    Text("Shared.Clear")
                }
            }
            ToolbarItemGroup(placement: .bottomBar) {
                CopyToolbarButton(disabled: items.isEmpty) {
                    UIPasteboard.general.string = items.reduce(into: "", { result, item in
                        result += "\(item.value)\n"
                    })
                }
            }
            ToolbarItemGroup(placement: .bottomBar) {
                Button(operationButtonLabel, systemImage: operationButtonIcon) {
                    performOperation()
                    operationFeedbackTrigger += 1
                }
                .buttonStyle(.glassProminent)
                .disabled(items.isEmpty)
                .sensoryFeedback(.impact(weight: .light), trigger: operationFeedbackTrigger)
            }
        }
        .onAppear {
            focusedField = .newItemField
        }
        .persistItems(
            key: "listOrderItems",
            fallbackKeys: ["shuffleListItems", "sortListItems"],
            items: $items
        )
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
