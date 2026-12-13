//
//  RandomLineChartView.swift
//  Random
//
//  Created by Claude on 2026/04/01.
//

import SwiftUI
import Charts

struct RandomLineChartView: View {

    @State var dataPoints: [ChartDataPoint] = []
    @State var pointCount: Float = 8

    var body: some View {
        Chart(dataPoints) { point in
            LineMark(
                x: .value("Chart.Index", point.label),
                y: .value("Chart.Value", point.value)
            )
            .interpolationMethod(.catmullRom)
            PointMark(
                x: .value("Chart.Index", point.label),
                y: .value("Chart.Value", point.value)
            )
        }
        .foregroundStyle(.blue)
        .frame(height: 250)
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task {
            regenerate()
        }
        .randomlyNavigation(title: "Chart.Line.ViewTitle")
        .toolBottomSheet(
            text: "Shared.Generate",
            icon: "sparkles",
            action: regenerate,
            copyValue: dataPoints.map { "\($0.label): \($0.value)" }.joined(separator: ", ")
        ) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Chart.PointCount.\(String(Int(pointCount)))")
                    .font(.subheadline.weight(.medium))
                Slider(value: $pointCount, in: 3...20, step: 1)
            }
        }
    }

    func regenerate() {
        animateChange {
            dataPoints = (0..<Int(pointCount)).map { index in
                ChartDataPoint(
                    label: "\(index + 1)",
                    value: Double.random(in: 0...100),
                    color: .blue
                )
            }
        }
    }
}
