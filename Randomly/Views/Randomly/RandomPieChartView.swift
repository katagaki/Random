//
//  RandomPieChartView.swift
//  Random
//
//  Created by Claude on 2026/04/01.
//

import SwiftUI
import Charts

struct RandomPieChartView: View {

    @State var dataPoints: [ChartDataPoint] = []
    @State var sliceCount: Float = 5

    var body: some View {
        Chart(dataPoints) { point in
            SectorMark(
                angle: .value("Chart.Value", point.value),
                innerRadius: .ratio(0.4),
                angularInset: 1.5
            )
            .foregroundStyle(point.color)
            .annotation(position: .overlay) {
                Text(point.label)
                    .font(.caption2)
                    .bold()
                    .foregroundStyle(.white)
            }
        }
        .frame(height: 280)
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task {
            regenerate()
        }
        .randomlyNavigation(title: "Chart.Pie.ViewTitle")
        .toolBottomSheet(
            text: "Shared.Generate",
            icon: "sparkles",
            action: regenerate,
            copyValue: dataPoints.map { "\($0.label): \(Int($0.value))%" }.joined(separator: ", ")
        ) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Chart.SliceCount.\(String(Int(sliceCount)))")
                    .font(.subheadline.weight(.medium))
                Slider(value: $sliceCount, in: 2...10, step: 1)
            }
        }
    }

    func regenerate() {
        animateChange {
            dataPoints = (0..<Int(sliceCount)).map { index in
                ChartDataPoint(
                    label: String(UnicodeScalar(65 + index)!),
                    value: Double.random(in: 5...50),
                    color: ChartDataPoint.chartColors[index % ChartDataPoint.chartColors.count]
                )
            }
        }
    }
}
