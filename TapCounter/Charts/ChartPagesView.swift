//
//  ChartPagesView.swift
//  TapCounter
//
//  Horizontally swipeable pages of charts shown on the Charts tab.
//  Add, remove, or reorder pages by editing `ChartPage`.
//

import SwiftUI

/// One swipeable page on the Charts tab. Case order is page order.
enum ChartPage: CaseIterable, Identifiable {
    case day7
    case dayNow

    var id: Self { self }
}

struct ChartPagesView: View {
    @State private var selection: ChartPage = .day7

    var body: some View {
        TabView(selection: $selection) {
            ForEach(ChartPage.allCases) { page in
                ChartPageContent(page: page)
                    // Leave room so the chart's axis labels don't sit under the page dots.
                    .padding(.bottom, 40)
                    .tag(page)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .always))
        // Gives the page dots a backing so they stay visible in Light Mode.
        .indexViewStyle(.page(backgroundDisplayMode: .always))
    }
}

/// The content for a single page. Each page is wrapped in a VStack because
/// chart views like `Day7Chart` return several top-level views, which a
/// paged TabView would otherwise split into separate pages.
private struct ChartPageContent: View {
    let page: ChartPage

    var body: some View {
        VStack {
            switch page {
            case .day7:
                Day7Chart()
            case .dayNow:
                DayNowChart()
            }
        }
    }
}

#Preview {
    ChartPagesView()
        .environment(CounterStore())
}
