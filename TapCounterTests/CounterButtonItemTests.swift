//
//  CounterButtonItemTests.swift
//  TapCounterTests
//

import Foundation
import Testing
@testable import TapCounter

struct CounterButtonItemTests {

    @Test func `Decoding fills in missing keys with defaults`() throws {
        // Shape of a file written before the newer fields existed.
        let json = #"{"id": "6F9619FF-8B86-D011-B42D-00C04FC964FF", "name": "Laps", "tapCount": 1, "displayCount": 4}"#
        let item = try JSONDecoder().decode(CounterButtonItem.self, from: Data(json.utf8))
        #expect(item.name == "Laps")
        #expect(item.displayCount == 4)
        #expect(item.events.isEmpty)
        #expect(!item.resetsDaily)
        #expect(item.allowsCountingDown)
        #expect(!item.isZeroed)
    }

    @Test func `Encoding then decoding round-trips`() throws {
        var item = CounterButtonItem(name: "Pushups", displayCount: 2, resetsDaily: true, allowsCountingDown: true)
        item.increment()
        let decoded = try JSONDecoder().decode(CounterButtonItem.self, from: JSONEncoder().encode(item))
        #expect(decoded == item)
    }

    @Test func increment() {
        var item = CounterButtonItem(name: "Pushups", displayCount: 5)
        item.increment( )
        #expect(item.displayCount == 6)
    }

    /// (starting count, allowsCountingDown, allowsNegativeCounts, expected count after decrement)
    @Test(arguments: [
        (5, true, false, 4),    // Counts down
        (5, false, false, 5),   // Ignored when counting down is disabled
        (0, true, false, 0),    // Stops at zero without negative counts
        (0, true, true, -1),    // Can go negative when allowed
    ])
    func decrement(start: Int, allowsCountingDown: Bool, allowsNegativeCounts: Bool, expected: Int) {
        var item = CounterButtonItem(name: "Score", displayCount: start,
                                     allowsCountingDown: allowsCountingDown,
                                     allowsNegativeCounts: allowsNegativeCounts)
        item.decrement()
        #expect(item.displayCount == expected)
    }

    @Test func `Toggle zero is ignored when disabled`() {
        var item = CounterButtonItem(name: "Laps", displayCount: 7)
        item.toggleZero()
        #expect(item.displayCount == 7)
        #expect(!item.isZeroed)
    }

    @Test func `Toggle zero zeroes then restores`() {
        var item = CounterButtonItem(name: "Laps", displayCount: 7, allowsZeroingToggle: true)

        item.toggleZero()
        #expect(item.displayCount == 0)
        #expect(item.isZeroed)
        #expect(item.savedValue == 7)

        item.toggleZero()
        #expect(item.displayCount == 7)
        #expect(!item.isZeroed)
    }

    @Test func `Increment while zeroed cancels restore`() {
        var item = CounterButtonItem(name: "Laps", displayCount: 3, allowsZeroingToggle: true)

        item.toggleZero() // zero -> 0 (saved 3)
        item.increment()  // 1, and no longer zeroed
        #expect(item.displayCount == 1)
        #expect(!item.isZeroed)

        item.toggleZero() // zero again -> 0 (saved 1)
        #expect(item.displayCount == 0)
        #expect(item.savedValue == 1)
        #expect(item.isZeroed)

        item.toggleZero() // restore -> 1
        #expect(item.displayCount == 1)
        #expect(!item.isZeroed)
    }

    // MARK: - Daily reset
    // A new item's lastEventDate is "now", so passing tomorrow simulates the first check after midnight.

    private let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: .now) ?? .now

    @Test func `Daily reset zeroes the count on a new day`() {
        var item = CounterButtonItem(name: "Water", displayCount: 5, resetsDaily: true)

        let didReset = item.dailyReset(tomorrow)
        #expect(didReset)
        #expect(item.displayCount == 0)
        #expect(item.lastEventDate == Calendar.current.startOfDay(for: tomorrow))
        #expect(item.events.last?.displayCount == 0)
    }

    @Test func `Daily reset does nothing on the same day`() {
        var item = CounterButtonItem(name: "Water", displayCount: 5, resetsDaily: true)

        let didReset = item.dailyReset(.now)
        #expect(!didReset)
        #expect(item.displayCount == 5)
        #expect(item.events.isEmpty)
    }

    @Test func `Daily reset does nothing when not enabled`() {
        var item = CounterButtonItem(name: "Water", displayCount: 5)

        let didReset = item.dailyReset(tomorrow)
        #expect(!didReset)
        #expect(item.displayCount == 5)
    }

    @Test func `Daily reset only happens once per day`() {
        var item = CounterButtonItem(name: "Water", displayCount: 5, resetsDaily: true)

        let firstReset = item.dailyReset(tomorrow)
        let secondReset = item.dailyReset(tomorrow)     // The reset event is stamped at midnight, so no second reset
        #expect(firstReset)
        #expect(!secondReset)
        #expect(item.events.count == 1)
    }
}
