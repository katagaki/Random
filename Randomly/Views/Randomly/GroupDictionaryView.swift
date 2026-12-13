//
//  GroupDictionaryView.swift
//  Random
//
//  Created by Claude on 2026/03/31.
//

import SwiftUI

struct GroupDictionaryView: View {

    @State var items: [SelectItem] = []
    @State var groupedItems: [[SelectItem]] = []
    @State var groupCount: Float = 2
    @State private var isShowingClearConfirmation: Bool = false

    var maxGroupCount: Float {
        max(Float(items.count), 2)
    }

    var body: some View {
        Group {
            if !groupedItems.isEmpty {
                List {
                    ForEach(groupedItems.indices, id: \.self) { index in
                        Section {
                            ForEach(groupedItems[index]) { item in
                                dictionaryRow(item: item)
                            }
                        } header: {
                            sectionHeader(index: index)
                        }
                    }
                }
                .listStyle(.plain)
                .toolBottomSheet(
                    text: "Group.Action",
                    icon: "rectangle.3.group",
                    action: group,
                    disabled: items.count < 2,
                    copyDisabled: groupedItems.isEmpty,
                    copyAction: copyGroups
                ) {
                    groupCountStepper
                }
            } else {
                DictionaryView(items: $items) {
                    Divider().padding(.horizontal, 16)
                    groupCountStepper
                        .padding(.horizontal, 18)
                        .padding(.vertical, 12)
                    Divider().padding(.horizontal, 16)
                    HStack(spacing: 10) {
                        Button(action: copyGroups) {
                            Label(.sharedCopy, systemImage: "doc.on.doc")
                                .font(.body.weight(.semibold))
                                .lineLimit(1)
                                .padding(.horizontal, 18)
                                .frame(minHeight: 48)
                                .background(.primary.opacity(0.08), in: Capsule())
                                .foregroundStyle(.primary)
                        }
                        .buttonStyle(.plain)
                        .disabled(groupedItems.isEmpty)
                        .opacity(groupedItems.isEmpty ? 0.4 : 1)

                        Button(action: group) {
                            Text("Group.Action")
                                .font(.body.weight(.semibold))
                                .lineLimit(1)
                                .frame(maxWidth: .infinity, minHeight: 48)
                                .background(Color.accentColor, in: Capsule())
                                .foregroundStyle(.white)
                        }
                        .buttonStyle(.plain)
                        .disabled(items.count < 2)
                        .opacity(items.count < 2 ? 0.45 : 1)
                    }
                    .padding(12)
                }
            }
        }
        .navigationTitle("Group.Dictionary.ViewTitle")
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
        .onChange(of: items) {
            groupCount = min(groupCount, maxGroupCount)
            groupedItems.removeAll()
        }
        .persistItems(key: "groupDictItems", items: $items)
    }

    private var groupCountStepper: some View {
        HStack {
            Text("Group.Dictionary.ViewTitle")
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

    @ViewBuilder
    func sectionHeader(index: Int) -> some View {
        Text("Group.GroupLabel.\(String(index + 1))")
            .font(.headline)
    }

    @ViewBuilder
    func dictionaryRow(item: SelectItem) -> some View {
        HStack(alignment: .center, spacing: 8.0) {
            Text(item.id)
                .font(.body)
                .foregroundStyle(.secondary)
            Spacer()
            Text(item.value)
                .font(.body)
        }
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
            text += group.map { "\($0.id): \($0.value)" }.joined(separator: "\n")
            text += "\n\n"
        }
        UIPasteboard.general.string = text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
