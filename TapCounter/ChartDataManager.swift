//
//  ChartDataManager.swift
//  TapCounter
//
//  Created by Bill Snook on 12/13/26.
//
//  ChartDataManager creates and sorts ChartData items in the chartDataList for Chart to display.
//

import Foundation
import Charts       // Only need for DateBin

struct ChartData: Codable, Hashable {
    let displayCount: Int   // The button's value after it was updated.
    let hourTime: Double    // The hour.minute at which the button was updated.
    let dayIndex: Int       // The day index at which the button was updated.

    init(_ displayCount: Int = 0, _ hourTime: Double = 0.0, _ dayIndex: Int = 0) {
        self.displayCount = displayCount
        self.hourTime = hourTime
        self.dayIndex = dayIndex
    }
}

typealias ChartDataList = [ChartData]
typealias ChartDataDays = [ChartDataList]


@Observable
class ChartDataManager {

    static let shared = ChartDataManager()

    var chartDataDays: ChartDataDays = []

    @ObservationIgnored var earliestHour = 24
    @ObservationIgnored var latestHour = 0

    var isEmpty: Bool  {
        return chartDataDays.isEmpty
    }


    init() {
//        print("ChartDataManager init")
        for _ in 0...6 {
            chartDataDays.append([ChartData]())
        }
    }

    @discardableResult func setupWith(_ tapsOpt: [TapEvent]?) -> Bool {
        print("ChartDataManager setupWith [TapEvent]")
        for _ in 0...6 {
            chartDataDays.append([ChartData]())
        }
        earliestHour = 24
        latestHour = 0
        guard let taps = tapsOpt else {
            print("ChartDataManager setup fails - no taps")
            return false
        }
        guard !taps.isEmpty else {
            print("ChartDataManager setup fails - empty taps, TapEvent input array")
            return false
        }
        let calendar = Calendar.current
        let startOfToday = calendar.startOfDay(for: .now)
        for tap in taps {
            if 0 != tap.displayCount {
                let tapTime = tap.timestamp
                // Whole calendar days between the tap's day and today; correct across month/year boundaries.
                guard let daysBack = calendar.dateComponents([.day], from: calendar.startOfDay(for: tapTime), to: startOfToday).day,
                      (0...6).contains(daysBack) else {
                    continue    // Skip taps older than 6 days (or in the future)
                }
                let tapHour = calendar.component(.hour, from: tapTime)
                if earliestHour > tapHour {
                    earliestHour = tapHour
                }
                if latestHour < tapHour {
                    latestHour = tapHour
                }
                let tapHourPlus = Double(tapHour) + ( Double(calendar.component(.minute, from: tapTime)) / 60.0 )    // x / 60 -- x : 0 ..< 60 == 0.0 ..< 1.0
                chartDataDays[0].append(ChartData(tap.displayCount, tapHourPlus, daysBack))
//                updateLists(ChartData(tap.displayCount, tapHourPlus, daysBack))
            }
        }

//        chartDataDays = tempChartList // .sorted {$0.hourTime < $1.hourTime}
        showChartData()
        return !isEmpty
    }

//    func setupWith(_ existingData: ChartDataList) {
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

//    private func updateLists(_ newChartData: ChartData) {
//        let daysBack = newChartData.dayIndex
//        for var chartDataList in chartDataDays {
//            if let chartData = chartDataList.first {
//
//            }
//            if chartDataDay.first?.dayIndex == index {
//                chartDataList = chartDataDay
//            }
//        }
//
//    }

    func showChartData() {
        guard !chartDataDays.isEmpty else {
            print("chartDataList is Empty")
            return
        }
        for i in 0...0 {
            print("\n  chartDataDays \(i)")
            let chartDataList = chartDataDays.first!
            for chartData in chartDataList {
                print("chartData(\(chartData.dayIndex)): \(chartData.displayCount) : \(chartData.hourTime)")
            }
        }
        print("  Earliest hour: \(earliestHour), Latest hour: \(latestHour)")
    }

}
