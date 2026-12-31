//
//  ChartsView.swift
//  TapCounter
//
//  The "Charts" tab -- will chart each button's tap history (from
//  TapEvents) by day/time.
//

import SwiftUI
import Charts

struct ChartsView: View {
    @Environment(CounterStore.self) private var store
    @EnvironmentObject var orientationInfo: OrientationManager

//    @State var chartDataManager = ChartDataManager.shared

    var earliestHour = 0
    var latestHour = 24

    var body: some View {
        NavigationStack {
            VStack {
                if store.buttons.isEmpty {      //chart.setupWith(store.buttons.first?.events) {
                    Text("Create buttons with taps first to see them here.")
                        .font(.title)
                        .foregroundStyle(.foreground)
                        .multilineTextAlignment(.center)
                } else {
                    ChartPagesView()
                        .environment(store)
                }
            }
            .padding(8)
        }
    }

    init() {
        print("ChartsView init")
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
