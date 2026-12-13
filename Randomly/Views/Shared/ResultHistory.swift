import SwiftUI

struct ResultHistoryItem: Identifiable, Equatable {
    let id = UUID()
    let value: String
    let displayText: String
    let timestamp: Date

    init(value: String, displayText: String? = nil, timestamp: Date = Date()) {
        self.value = value
        self.displayText = displayText ?? value
        self.timestamp = timestamp
    }
}

extension Array where Element == ResultHistoryItem {
    mutating func record(_ value: String, displayText: String? = nil, limit: Int = 15) {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        if first?.value == value { return }
        insert(ResultHistoryItem(value: value, displayText: displayText), at: 0)
        if count > limit {
            removeSubrange(limit...)
        }
    }
}

struct ResultHistoryButton: View {
    @Binding var items: [ResultHistoryItem]
    var onRestore: ((ResultHistoryItem) -> Void)?

    @State private var isPresented: Bool = false

    var body: some View {
        Button {
            isPresented = true
        } label: {
            Label(.sharedHistory, systemImage: "clock")
        }
        .disabled(items.isEmpty)
        .popover(isPresented: $isPresented) {
            ResultHistoryPopoverView(
                items: $items,
                onRestore: onRestore,
                dismiss: { isPresented = false }
            )
            .presentationCompactAdaptation(.popover)
        }
    }
}

private struct ResultHistoryPopoverView: View {
    @Binding var items: [ResultHistoryItem]
    var onRestore: ((ResultHistoryItem) -> Void)?
    var dismiss: () -> Void

    @State private var copiedItemId: UUID?
    @State private var copyFeedbackTrigger: Int = 0
    @State private var copyResetTask: Task<Void, Never>?

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(.sharedHistory)
                    .font(.headline)
                Spacer()
                if !items.isEmpty {
                    Button(.sharedClearHistory, role: .destructive) {
                        items.removeAll()
                        dismiss()
                    }
                    .font(.subheadline)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            .padding(.bottom, 12)

            Divider()

            if items.isEmpty {
                ContentUnavailableView(
                    .sharedHistoryEmpty,
                    systemImage: "clock"
                )
                .frame(maxWidth: .infinity, minHeight: 140)
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(items) { item in
                            historyRow(item)
                            if item.id != items.last?.id {
                                Divider()
                                    .padding(.leading, 20)
                            }
                        }
                    }
                    .padding(.bottom, 6)
                }
            }
        }
        .frame(minWidth: 280, idealWidth: 300, maxHeight: 340)
        .sensoryFeedback(.success, trigger: copyFeedbackTrigger)
    }

    @ViewBuilder
    private func historyRow(_ item: ResultHistoryItem) -> some View {
        HStack(spacing: 12) {
            Button {
                if let onRestore {
                    onRestore(item)
                    dismiss()
                } else {
                    copyItem(item)
                }
            } label: {
                Text(item.displayText)
                    .font(.body)
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Button {
                copyItem(item)
            } label: {
                Image(systemName: copiedItemId == item.id ? "checkmark" : "doc.on.doc")
                    .contentTransition(.symbolEffect(.replace))
                    .foregroundStyle(copiedItemId == item.id ? .green : .secondary)
                    .frame(width: 28, height: 28)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(copiedItemId == item.id ? .sharedCopied : .sharedCopy))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
    }

    private func copyItem(_ item: ResultHistoryItem) {
        UIPasteboard.general.string = item.value
        copiedItemId = item.id
        copyFeedbackTrigger += 1
        copyResetTask?.cancel()
        copyResetTask = Task {
            try? await Task.sleep(for: .seconds(1.5))
            guard !Task.isCancelled else { return }
            if copiedItemId == item.id {
                copiedItemId = nil
            }
        }
    }
}

struct ResultHistoryModifier: ViewModifier {
    @Binding var items: [ResultHistoryItem]
    var onRestore: ((ResultHistoryItem) -> Void)?

    func body(content: Content) -> some View {
        content
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    ResultHistoryButton(items: $items, onRestore: onRestore)
                }
            }
    }
}

extension View {
    func resultHistory(
        _ items: Binding<[ResultHistoryItem]>,
        onRestore: ((ResultHistoryItem) -> Void)? = nil
    ) -> some View {
        modifier(ResultHistoryModifier(items: items, onRestore: onRestore))
    }
}
