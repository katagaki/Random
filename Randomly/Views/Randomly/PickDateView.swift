//
//  PickDateView.swift
//  Random
//
//  Created by シンジャスティン on 2023/08/29.
//

import SwiftUI

struct PickDateView: View {

    @State var generatedDate: Date = Date()
    @State var startDate: Date = Date(timeIntervalSince1970: 885686400)
    @State var endDate: Date = Date()
    @FocusState var isTextFieldActive: Bool
    @State private var history: [ResultHistoryItem] = []
    @State private var historyDates: [String: Date] = [:]

    var body: some View {
        LargeDisplayTextView(formattedDate())
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .task {
                regenerate()
            }
            .randomlyNavigation(title: "Generate.Date.ViewTitle")
            .resultHistory($history) { item in
                if let date = historyDates[item.value] {
                    animateChange {
                        generatedDate = date
                    }
                }
            }
            .toolBottomSheet(
                text: "Shared.Pick",
                icon: "sparkles",
                action: regenerate,
                disabled: endDate <= startDate,
                copyValue: formattedDate()
            ) {
                HStack(spacing: 8) {
                    Text("Shared.RangeFrom")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                    DatePicker("", selection: $startDate, displayedComponents: [.date])
                        .labelsHidden()
                    Text("Shared.RangeTo")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                    DatePicker("", selection: $endDate, displayedComponents: [.date])
                        .labelsHidden()
                    Spacer(minLength: 0)
                }
            }
    }

    func regenerate() {
        animateChange {
            let startInterval = startDate.timeIntervalSince1970
            let endInterval = endDate.timeIntervalSince1970
            let randomInterval = TimeInterval.random(in: startInterval...endInterval)
            generatedDate = Date(timeIntervalSince1970: randomInterval)
        }
        let formatted = formattedDate()
        historyDates[formatted] = generatedDate
        history.record(formatted)
    }

    func formattedDate() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .none
        return formatter.string(from: generatedDate)
    }
}
