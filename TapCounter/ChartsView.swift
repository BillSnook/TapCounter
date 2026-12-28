//
//  ChartsView.swift
//  TapCounter
//
//  The "Charts" tab -- will chart each button's tap history (from
//  TapEvents) by day/time.
//

import SwiftUI
import Charts

//func formatMonthDate(_ thisDate: Date = Date())-> String {
//    dateFormatter.locale = Locale(identifier: "en_US")
//    dateFormatter.setLocalizedDateFormatFromTemplate("MM/dd EEE h:mm:SS")
//    return dateFormatter.string(from: thisDate)
//}

struct ChartsView: View {
    @Environment(CounterStore.self) private var store
    @EnvironmentObject var orientationInfo: OrientationManager

    var chartDataManager = ChartDataManager.shared

    var earliestHour = 0
    var latestHour = 24

    var body: some View {
        NavigationStack {
            List {
                if chartDataManager.isEmpty {      //chart.setupWith(store.buttons.first?.events) {
                    Text("Create buttons with taps first to see them here.")
                        .font(.title)
                        .foregroundStyle(.foreground)
                        .multilineTextAlignment(.center)
                        .listRowBackground(Color.clear)
                } else {
                    Chart {
                        ForEach(chartDataManager.chartDataDays[0], id: \.self) { chartData in
                            LineMark(
                                x: .value("Count", chartData.displayCount),
                                y: .value("Hour", chartData.hourTime)
                            )
                            .foregroundStyle(by: .value("Day", String(chartData.dayIndex)))
                        }
                    }
//                    Chart(chartDataManager.chartDataDays[0], id: \.self) { chartData in
////                        ForEach(chartDataList, id: \.self) { chartData in
//                            PointMark(
//                                x: .value("Count", chartData.displayCount),
//                                y: .value("Hour", chartData.hourTime)
//                            )
////                            .symbol(by: .value("Day", chartData.dayIndex))
////                            .foregroundStyle(by: .value("Day", chartData.dayIndex))
////                        }
//                    }
                    .padding(4)
                    .frame(height: chartHeight())
                    .chartYScale(domain: limitMarks())
                    .chartYAxis {       // Y-Axis: Display marks at specified positions
                        AxisMarks(values: evenMarks()) { value in
                            if let hour = value.as(Int.self) {
                                switch hour {
                                    case 12:
                                        AxisValueLabel("Noon")
                                    case 13..<24:
                                        AxisValueLabel("\(hour - 12)")
                                    case 0, 24:
                                        AxisValueLabel("12")
                                    default:
                                        AxisValueLabel(String(hour))
                                }
                            }
                        }
                        AxisMarks(values: allMarks()) { value in
                            AxisGridLine()
                        }
                    }
                    .chartForegroundStyleScale(["0": .blue, "1": .yellow, "2": .orange, "3": .green, "4": .red, "5": .purple, "6": .pink])
                }
            }
            .padding(4)
            .navigationTitle("Tap Count Charts")
            .onAppear() {
                print("ChartsView onAppear for List, data set")
                chartDataManager.setupWith(store.buttons.first?.events)
            }
        }
    }

    init() {
        print("ChartsView init")
    }

    private func limitMarks() -> ClosedRange<Int> {
        let earliestHour = chartDataManager.earliestHour % 2 == 0 ? chartDataManager.earliestHour : chartDataManager.earliestHour - 1
        let latestHour = chartDataManager.latestHour % 2 != 0 ? chartDataManager.latestHour + 1 : chartDataManager.latestHour + 2
//        print("limitMarks, earliest: \(earliestHour), latest: \(latestHour)")
        if latestHour < earliestHour {
            return earliestHour...earliestHour
        }
        return earliestHour...latestHour
    }

    private func evenMarks() -> [Int] {
        let earliestHour = chartDataManager.earliestHour % 2 == 0 ? chartDataManager.earliestHour : chartDataManager.earliestHour - 1
        let latestHour = chartDataManager.latestHour % 2 != 0 ? chartDataManager.latestHour + 1 : chartDataManager.latestHour + 2
//        print("evenMarks, earliest: \(earliestHour), latest: \(latestHour)")
        return Array(stride(from: earliestHour, through: latestHour, by: 2))
    }

    private func allMarks() -> [Int] {
        let earliestHour = chartDataManager.earliestHour % 2 == 0 ? chartDataManager.earliestHour : chartDataManager.earliestHour - 1
        let latestHour = chartDataManager.latestHour % 2 != 0 ? chartDataManager.latestHour + 1 : chartDataManager.latestHour + 2
//        print("allMarks, earliest: \(earliestHour), latest: \(latestHour)")
        return Array(stride(from: earliestHour, through: latestHour, by: 1))
    }

    private func chartHeight() -> CGFloat {
        if orientationInfo.orientation.isLandscape {
            return 190
        } else {
            return 500
        }
    }
}

#Preview {
    ChartsView()
        .environment(CounterStore())
}
