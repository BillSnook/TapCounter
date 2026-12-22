//
//  ChartDataManager.swift
//  TapCounter
//
//  Created by Bill Snook on 12/13/26.
//
//  ChartDataManager creates and sorts ChartData items in the chartDataList for Chart to display.
//

import Foundation

struct ChartData: Codable, Hashable {
    let displayCount: Int   // The button's value after it was updated.
    let timestamp: Date     // The time at which the button was updated.
    let dayLess: Date        // The day at which the button was updated.

    init(_ displayCount: Int = 0, _ timestamp: Date = .now, _ dayLess: Date = .now) {
        self.displayCount = displayCount
        self.timestamp = timestamp
        self.dayLess = dayLess
    }
}

@Observable
class ChartDataManager {

//    static let shared = ChartDataManager()

    var chartDataList: [ChartData] = []

    @ObservationIgnored var earliestTime = Date.now
    @ObservationIgnored var latestTime = Date.distantPast

    init() {
        print("ChartDataManager init")
    }

    @discardableResult func setupWith(_ tapsOpt: [TapEvent]?) -> Bool {
        guard let taps = tapsOpt else {
            print("ChartDataManager setup fails - no taps")
            return false
        }
        print("ChartDataManager setupWith [TapEvent]")
        chartDataList = []
        earliestTime = .now
        latestTime = .distantPast
        guard !taps.isEmpty else {
            return false
        }
        var tempChartList: [ChartData] = []
        for tap in taps {
            if 0 != tap.displayCount {
                let tapTime = tap.timestamp // TODO: need to calulate time per day, not total
                if earliestTime > tapTime {
                    earliestTime = tapTime
                }
                if latestTime < tapTime {
                    latestTime = tapTime
                }
//            let calendar = Calendar.current
//            let now = Date()
//            let midnight = calendar.startOfDay(for: now)
//            let day = calendar.date(byAdding: .day, value: -1, to: midnight) ?? Date()
//            let tapDay = calendar.component(.day, from: tapTime) ?? tapTime
                let tapDayless = Date()
                print("chartData: \(tap.displayCount) : \(formatDate(tapTime)) : \(formatDate(tapDayless))")
                tempChartList.append(ChartData(tap.displayCount, tapTime, tapDayless))
            }
        }

        let calendar = Calendar.current     // Set time limits to hour intervals
        let eHour = calendar.component(.hour, from: earliestTime)
        let mDate = calendar.startOfDay(for: Date())
        earliestTime = calendar.date(bySetting: .hour, value: eHour, of: mDate) ?? earliestTime
        let lHour = calendar.component(.hour, from: latestTime)
        latestTime = calendar.date(bySetting: .hour, value: lHour + 1, of: mDate) ?? latestTime

        chartDataList = tempChartList.sorted {$0.timestamp < $1.timestamp}
//        showChartData()
        return !isEmpty()
    }

//    func setupWith(_ existingData: [ChartData]) {
//        guard !existingData.isEmpty else {
//            return
//        }
//        earliestTime = .now
//        latestTime = .distantPast
//        for chartData in existingData {
//            let tapTime = chartData.timestamp
//            if earliestTime > tapTime {
//                earliestTime = tapTime
//            }
//            if latestTime < tapTime {
//                latestTime = tapTime
//            }
//        }
//        chartDataList = existingData.sorted {$0.timestamp < $1.timestamp}
//        showChartData()
//    }

    func isEmpty() -> Bool {
        chartDataList.isEmpty || earliestTime > latestTime
    }

    func showChartData() {

        for chartData in chartDataList {
            print("chartData: \(chartData.displayCount) : \(formatDate(chartData.timestamp))")
        }
        print("  Earliest: \(formatDate(earliestTime)), Latest: \(formatDate(latestTime))")
    }
}
