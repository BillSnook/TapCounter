//
//  Day7Chart.swift
//  TapCounter
//
//  Created by Bill Snook on 12/29/26.
//

import SwiftUI
import Charts

struct Day7Chart: View {
    @Environment(CounterStore.self) private var store

    var chartDataManager = ChartDataManager.shared

    let legends = ["Today", "Yesterday", "2", "3", "4", "5", "6 days ago"]

    var body: some View {
        Text("Tap Count vs Time-of-Day for \(chartDataManager.buttonName)")
            .font(.subheadline)
            .foregroundStyle(.foreground)
            .multilineTextAlignment(.center)
            .padding(0)

        Chart {
            ForEach(chartDataManager.chartDataList, id: \.self) { chartData in
                LineMark(
                    x: .value("Count", chartData.displayCount),
                    y: .value("Hour", chartData.hourTime)
                )
                .foregroundStyle(by: .value("Day", legends[chartData.dayIndex]))
                PointMark(
                    x: .value("Count", chartData.displayCount),
                    y: .value("Hour", chartData.hourTime)
                )
                .foregroundStyle(by: .value("Day", legends[chartData.dayIndex]))
            }
            RuleMark(
                y: .value("MeetingHour", 16.33)
            )
            .foregroundStyle(.green.opacity(0.3))
        }

        .chartXScale(domain: limitXMarks())
        .chartXAxis {       // X-Axis: Display marks every second count
            AxisMarks(values: evenXMarks()) { value in
                AxisValueLabel()
            }
            AxisMarks(values: allXMarks()) { value in
                if let count = value.as(Int.self), count % 2 == 0 {
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 1.0))
                } else {
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                }
            }
        }

        .chartYScale(domain: limitYMarks())
        .chartYAxis {       // Y-Axis: Display marks every other hour
            AxisMarks(values: evenYMarks()) { value in
                if let hour = value.as(Int.self) {
                    switch hour {
                        case 12:
                            AxisValueLabel("Noon")
                        case 0, 24:
                            AxisValueLabel("Midnight")
                        case 1..<12:
                            AxisValueLabel(String(hour) + " am")
                        default:    // 13..<24
                            AxisValueLabel(String(hour - 12) + " pm")
                    }
                }
            }
            AxisMarks(values: allYMarks()) { value in
                if let count = value.as(Int.self), count % 2 == 0 {
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 1.0))
                } else {
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                }
                AxisTick()
            }
        }

        .chartForegroundStyleScale([
            legends[0]: .blue,
            legends[1]: .cyan.opacity(0.8),
            legends[2]: .green.opacity(0.4),
            legends[3]: .yellow.opacity(0.5),
            legends[4]: .red.opacity(0.3),
            legends[5]: .brown.opacity(0.4),
            legends[6]: .purple.opacity(0.2)
        ])

        .onAppear() {
            print("ChartsView onAppear for Chart, data gets set here")
            chartDataManager.setupWith(store.buttons.first)
        }
    }

    init() {
        print("Day7Chart init")
    }

    private func limitXMarks() -> ClosedRange<Int> {
        let highest = chartDataManager.highestCount % 2 == 0 ? chartDataManager.highestCount + 2 : chartDataManager.highestCount + 1
        print("limitXMarks, highest: \(highest)")
        return 0...highest
    }

    private func evenXMarks() -> [Int] {
        let highest = chartDataManager.highestCount % 2 == 0 ? chartDataManager.highestCount + 2 : chartDataManager.highestCount + 1
//        print("evenXMarks, highest: \(highest")
        return Array(stride(from: 0, through: highest, by: 2))
    }

    private func allXMarks() -> [Int] {
        let highest = chartDataManager.highestCount % 2 == 0 ? chartDataManager.highestCount + 2 : chartDataManager.highestCount + 1
//        print("allXMarks, highest: \(highest)
        return Array(stride(from: 0, through: highest, by: 1))
    }

    private func limitYMarks() -> ClosedRange<Int> {
        let earliestHour = chartDataManager.earliestHour % 2 == 0 ? chartDataManager.earliestHour : chartDataManager.earliestHour - 1
        let latestHour = chartDataManager.latestHour % 2 != 0 ? chartDataManager.latestHour + 1 : chartDataManager.latestHour + 2
        print("limitYMarks, earliest: \(earliestHour), latest: \(latestHour)")
        if latestHour < earliestHour {
            return earliestHour...earliestHour
        }
        return earliestHour...latestHour
    }

    private func evenYMarks() -> [Int] {
        let earliestHour = chartDataManager.earliestHour % 2 == 0 ? chartDataManager.earliestHour : chartDataManager.earliestHour - 1
        let latestHour = chartDataManager.latestHour % 2 == 0 ? chartDataManager.latestHour + 2 : chartDataManager.latestHour + 1
//        print("evenYMarks, earliest: \(earliestHour), latest: \(latestHour)")
        return Array(stride(from: earliestHour, through: latestHour, by: 2))
    }

    private func allYMarks() -> [Int] {
        let earliestHour = chartDataManager.earliestHour % 2 == 0 ? chartDataManager.earliestHour : chartDataManager.earliestHour - 1
        let latestHour = chartDataManager.latestHour % 2 == 0 ? chartDataManager.latestHour + 2 : chartDataManager.latestHour + 1
//        print("allYMarks, earliest: \(earliestHour), latest: \(latestHour)")
        return Array(stride(from: earliestHour, through: latestHour, by: 1))
    }

}

#Preview {
    Day7Chart()
        .environment(CounterStore())
}
