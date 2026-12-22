//
//  ChartsView.swift
//  TapCounter
//
//  The "Charts" tab -- will chart each button's tap history (from
//  TapEvents) by day/time.
//

import SwiftUI
import Charts

func formatMonthDate(_ thisDate: Date = Date())-> String {
    dateFormatter.locale = Locale(identifier: "en_US")
    dateFormatter.setLocalizedDateFormatFromTemplate("MM/dd EEE h:mm:SS")
    return dateFormatter.string(from: thisDate)
}

//struct eventBin {
//    let date: Date
//    let amount: Int
//}

//let chartDataManager = ChartDataManager.shared

//var eventBins = [eventBin]()


struct ChartsView: View {
    @Environment(CounterStore.self) private var store
    @EnvironmentObject var orientationInfo: OrientationManager

    var chartDataManager = ChartDataManager()

    var body: some View {
        NavigationStack {
            List {
                if chartDataManager.setupWith(store.buttons.first?.events) {
                    Text("Create buttons with taps first to see them here.")
                        .font(.title)
                        .foregroundStyle(.foreground)
                        .multilineTextAlignment(.center)
                        .listRowBackground(Color.clear)
                } else {
//                    if orientationInfo.orientation.isPortrait
////                        && orientationInfo.orientation.isValidInterfaceOrientation
//                    {
//                        ForEach(store.buttons) { button in
//                            VStack(alignment: .leading, spacing: 4) {
//                                Text("\(button.name)")
//                                    .font(.title2.monospacedDigit())
////                                    .alignment(.leading)
//                                ForEach(button.events) { event in
//                                    HStack() {
//                                        Text("\(event.displayCount)")
//                                            .font(.headline.monospacedDigit())
//                                        Spacer(minLength: 4)
//                                        Text("\(formatMonthDate(event.timestamp))")
//                                            .font(.headline.monospacedDigit())
//                                    }
////                                .padding(.vertical, 4)
//                                }
//                            }
//                            .padding(16)
//                        }
//                    }
                    if orientationInfo.orientation.isPortrait {
                        Chart(chartDataManager.chartDataList, id: \.self) { chartData in
                            PointMark(
                                x: .value("Date", chartData.timestamp),
                                y: .value("Count", chartData.displayCount + 5)
                            )
                        }
                        .padding(8)
                        .frame(height: 300)
                    } else {
                        Chart(chartDataManager.chartDataList, id: \.self) { chartData in
                            PointMark(
                                x: .value("Count", chartData.displayCount + 5),
                                y: .value("Date", chartData.timestamp)
                            )
                        }
                        .padding(8)
                        .frame(height: 300)
                    }
//                    .chartYScale(domain: chartDataManager.earliestTime...chartDataManager.latestTime)
//                    .chartYAxis(.visible)
                }
            }
            .padding(.horizontal, 8)
            .navigationTitle("Tap Count Charts V5")
//            onAppear() {
//                print("ChartsView onAppear for List")
//                chartDataManager.setupWith(store.buttons.first!.events)
//            }
        }
    }

//    @discardableResult private func setupData(_ buttonList: [CounterButtonItem]) -> Bool {
//
//        guard !buttonList.isEmpty else { return false }
//        guard let button = buttonList.first else { return false }
//        chartDataManager.setupWith(button.events)
////        for chartData in chartDataManager.chartDataList {
////        }
//        chartDataManager.showChartData()
//        return true
//    }
}

#Preview {
    ChartsView()
        .environment(CounterStore())
}
