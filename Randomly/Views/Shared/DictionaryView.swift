//
//  DictionaryView.swift
//  Random
//
//  Created by シンジャスティン on 2023/08/28.
//

import SwiftUI

struct DictionaryView<Content: View>: View {

    @State var newItemKey: String = ""
    @State var newItemValue: String = ""
    @Binding var items: [SelectItem]
    @State var isAddingNewItem: Bool = false
    @FocusState var focusedField: FocusedField?
    @ViewBuilder var bottomView: () -> Content

    var body: some View {
        ScrollViewReader { scrollView in
            List {
                ForEach(items, id: \.self) { item in
                    HStack(alignment: .center, spacing: 8.0) {
                        Text(item.id)
                            .font(.body)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(item.value)
                            .font(.body)
                    }
                }
                .onDelete { indexSet in
                    items.remove(atOffsets: indexSet)
                }
            }
            .listStyle(.plain)
            .padding(.bottom, -8.0)
            .onChange(of: items) {
                if items.count > 0 && isAddingNewItem {
                    scrollView.scrollTo(items.last!, anchor: .bottom)
                    isAddingNewItem = false
                }
            }
            .overlay {
                if items.count == 0 {
                    VStack(alignment: .center, spacing: 8.0) {
                        Image(systemName: "questionmark.square.dashed")
                            .resizable()
                            .frame(width: 32,
                                   height: 32)
                            .foregroundStyle(.secondary)
                        Text("Shared.List.NoItems")
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 0) {
                    HStack(alignment: .center, spacing: 8.0) {
                        TextField("Shared.List.NewItem.Key", text: $newItemKey)
                            .submitLabel(.next)
                            .focused($focusedField, equals: .keyField)
                            .onSubmit {
                                focusedField = .valueField
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
                        TextField("Shared.List.NewItem.Value", text: $newItemValue)
                            .submitLabel(.done)
                            .focused($focusedField, equals: .valueField)
                            .onSubmit {
                                addNewItem()
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
                        Button {
                            addNewItem()
                            focusedField = .keyField
                        } label: {
                            Image(systemName: "plus")
                                .font(.body.weight(.semibold))
                                .frame(width: 34, height: 34)
                                .background(Color.accentColor.opacity(0.16), in: Circle())
                                .foregroundStyle(Color.accentColor)
                        }
                        .buttonStyle(.plain)
                        .disabled(newItemKey.isEmpty || newItemValue.isEmpty)
                        .opacity(newItemKey.isEmpty || newItemValue.isEmpty ? 0.4 : 1)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)

                    bottomView()
                }
                .frame(maxWidth: 520)
                .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 30, style: .continuous))
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
            }
        }
        .onAppear {
            if !items.isEmpty {
                focusedField = .keyField
            }
        }
    }

    func addNewItem() {
        if newItemKey != "" && newItemValue != "" {
            isAddingNewItem = true
            items.append(
                SelectItem(id: newItemKey,
                           value: newItemValue))
            newItemKey = ""
            newItemValue = ""
        }
    }

    enum FocusedField: Hashable {
        case keyField
        case valueField
    }
}
