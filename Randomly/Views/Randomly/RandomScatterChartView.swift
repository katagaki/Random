//
//  RandomScatterChartView.swift
//  Random
//
//  Created by Claude on 2026/04/01.
//

import SwiftUI
import Charts

struct ScatterDataPoint: Identifiable {
    let id = UUID()
    let xValue: Double
    let yValue: Double
}

struct RandomScatterChartView: View {

    @State var dataPoints: [ScatterDataPoint] = []
    @State var pointCount: Float = 15

    var body: some View {
        Chart(dataPoints) { point in
            PointMark(
                x: .value("Chart.X", point.xValue),
                y: .value("Chart.Y", point.yValue)
            )
            .symbolSize(50)
        }
        .foregroundStyle(.purple)
        .frame(height: 250)
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task {
            regenerate()
        }
        .randomlyNavigation(title: "Chart.Scatter.ViewTitle")
        .toolBottomSheet(
            text: "Shared.Generate",
            icon: "sparkles",
            action: regenerate,
            copyValue: dataPoints.map {
                "(\(String(format: "%.1f", $0.xValue)), \(String(format: "%.1f", $0.yValue)))"
            }.joined(separator: ", ")
        ) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Chart.PointCount.\(String(Int(pointCount)))")
                    .font(.subheadline.weight(.medium))
                Slider(value: $pointCount, in: 5...50, step: 1)
            }
        }
    }

    func regenerate() {
        animateChange {
            dataPoints = (0..<Int(pointCount)).map { _ in
                ScatterDataPoint(
                    xValue: Double.random(in: 0...100),
                    yValue: Double.random(in: 0...100)
                )
            }
        }
    }
}
