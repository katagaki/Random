//
//  SortShuffleDictionaryView.swift
//  Random
//
//  Created by シンジャスティン on 2023/08/28.
//

import SwiftUI

struct SortShuffleDictionaryView: View {

    @State var mode: DictionaryOperationMode
    @State var items: [SelectItem] = []
    @State private var sortByKeyFeedbackTrigger: Int = 0
    @State private var isShowingClearConfirmation: Bool = false

    init(mode: DictionaryOperationMode = .shuffle) {
        self._mode = State(initialValue: mode)
    }

    var body: some View {
        DictionaryView(items: $items) {
            Divider().padding(.horizontal, 16)
            Picker("Dictionary.Order.Mode", selection: $mode) {
                ForEach(DictionaryOperationMode.allCases, id: \.self) { operationMode in
                    Text(LocalizedStringKey(operationMode.rawValue)).tag(operationMode)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            Divider().padding(.horizontal, 16)
            HStack(spacing: 10) {
                Button {
                    UIPasteboard.general.string = items.reduce(into: "", { result, item in
                        result += "\(item.value)\n"
                    })
                } label: {
                    Label(.sharedCopy, systemImage: "doc.on.doc")
                        .font(.body.weight(.semibold))
                        .lineLimit(1)
                        .padding(.horizontal, 16)
                        .frame(minHeight: 48)
                        .background(.primary.opacity(0.08), in: Capsule())
                        .foregroundStyle(.primary)
                }
                .buttonStyle(.plain)
                .disabled(items.isEmpty)
                .opacity(items.isEmpty ? 0.4 : 1)

                switch mode {
                case .sort:
                    Button {
                        items.sort { $0.id < $1.id }
                        sortByKeyFeedbackTrigger += 1
                    } label: {
                        Text("Shared.Sort.ByKey")
                            .font(.body.weight(.semibold))
                            .lineLimit(1)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background(.primary.opacity(0.08), in: Capsule())
                            .foregroundStyle(.primary)
                    }
                    .buttonStyle(.plain)
                    .disabled(items.isEmpty)
                    .opacity(items.isEmpty ? 0.4 : 1)
                    .sensoryFeedback(.impact(weight: .light), trigger: sortByKeyFeedbackTrigger)

                    Button {
                        items.sort { $0.value < $1.value }
                        sortByKeyFeedbackTrigger += 1
                    } label: {
                        Text("Shared.Sort.ByValue")
                            .font(.body.weight(.semibold))
                            .lineLimit(1)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background(Color.accentColor, in: Capsule())
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                    .disabled(items.isEmpty)
                    .opacity(items.isEmpty ? 0.45 : 1)

                case .shuffle:
                    Button {
                        items.shuffle()
                        sortByKeyFeedbackTrigger += 1
                    } label: {
                        Text("Shared.Shuffle")
                            .font(.body.weight(.semibold))
                            .lineLimit(1)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background(Color.accentColor, in: Capsule())
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                    .disabled(items.isEmpty)
                    .opacity(items.isEmpty ? 0.45 : 1)
                    .sensoryFeedback(.impact(weight: .light), trigger: sortByKeyFeedbackTrigger)
                }
            }
            .padding(12)
        }
        .navigationTitle("Dictionary.Order.ViewTitle")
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
        .persistItems(
            key: "dictOrderItems",
            fallbackKeys: ["shuffleDictItems", "sortDictItems"],
            items: $items
        )
    }
}
