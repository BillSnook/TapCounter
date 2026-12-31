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


@Observable
class ChartDataManager {

    static let shared = ChartDataManager()

    var chartDataList: ChartDataList = []

    @ObservationIgnored var buttonName = ""
    @ObservationIgnored var earliestHour = 24
    @ObservationIgnored var latestHour = 0
    @ObservationIgnored var highestCount = 0

    @ObservationIgnored var isEmpty: Bool  {
        return chartDataList.isEmpty
    }


    @discardableResult func setupWith(_ button: CounterButtonItem?) -> Bool {
        guard let tapButton = button else {
            print("ChartDataManager setup fails - no button")
            return false
        }
        buttonName = tapButton.name
        let events = tapButton.events
        guard !events.isEmpty else {
            print("ChartDataManager setup fails - empty taps, events from \(buttonName) button")
            return false
        }
        print("ChartDataManager for \(buttonName) setupWith [TapEvent]")
        chartDataList = []
        earliestHour = 24
        latestHour = 0
        highestCount = 0
        let calendar = Calendar.current
        let startOfToday = calendar.startOfDay(for: .now)
        for tap in events {
            if 0 != tap.displayCount {
                let tapTime = tap.timestamp
                // Whole calendar days between the tap's day and today; correct across month/year boundaries.
                guard let daysBack = calendar.dateComponents([.day], from: calendar.startOfDay(for: tapTime), to: startOfToday).day,
                      (0...6).contains(daysBack) else {
                    continue    // Skip events older than 6 days (or in the future)
                }
                let tapHour = calendar.component(.hour, from: tapTime)
                if earliestHour > tapHour {
                    earliestHour = tapHour
                }
                if latestHour < tapHour {
                    latestHour = tapHour
                }
                if highestCount < tap.displayCount {
                    highestCount = tap.displayCount
                }
                let tapHourPlus = Double(tapHour) + ( Double(calendar.component(.minute, from: tapTime)) / 60.0 )    // x / 60 -- x : 0 ..< 60 == 0.0 ..< 1.0
                chartDataList.append(ChartData(tap.displayCount, tapHourPlus, daysBack))
            }
        }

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

    func showChartData() {
        guard !chartDataList.isEmpty else {
            print("chartDataList is Empty")
            return
        }
        print("\nchartData for \(buttonName), earliest hour: \(earliestHour), latest hour: \(latestHour), highest count \(highestCount)")
        for chartData in chartDataList {
            print(" chartData(\(chartData.dayIndex)): \(chartData.displayCount) : \(chartData.hourTime)")
        }
    }

}
