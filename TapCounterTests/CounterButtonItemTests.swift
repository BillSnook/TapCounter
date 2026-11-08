//
//  CounterButtonItemTests.swift
//  TapCounterTests
//

import XCTest
@testable import TapCounter

final class CounterButtonItemTests: XCTestCase {

    func testIncrement() {
        var item = CounterButtonItem(name: "Pushups", displayCount: 5)
        item.increment()
        XCTAssertEqual(item.displayCount, 6)
    }

    func testDecrement() {
        var item = CounterButtonItem(name: "Pushups", displayCount: 5, allowsCountingDown: true)
        item.decrement()
        XCTAssertEqual(item.displayCount, 4)
    }

    func testDecrementIgnoredWhenCountingDownDisabled() {
        var item = CounterButtonItem(name: "Pushups", displayCount: 5)
        item.decrement()
        XCTAssertEqual(item.displayCount, 5)
    }

    func testDecrementStopsAtZeroWithoutNegativeCounts() {
        var item = CounterButtonItem(name: "Pushups", displayCount: 0, allowsCountingDown: true)
        item.decrement()
        XCTAssertEqual(item.displayCount, 0)
    }

    func testDecrementCanGoNegative() {
        var item = CounterButtonItem(name: "Score", displayCount: 0, allowsCountingDown: true, allowsNegativeCounts: true)
        item.decrement()
        XCTAssertEqual(item.displayCount, -1)
    }

    func testToggleZeroIgnoredWhenDisabled() {
        var item = CounterButtonItem(name: "Laps", displayCount: 7)
        item.toggleZero()
        XCTAssertEqual(item.displayCount, 7)
        XCTAssertFalse(item.isZeroed)
    }

    func testToggleZeroZeroesThenRestores() {
        var item = CounterButtonItem(name: "Laps", displayCount: 7, allowsZeroingToggle: true)

        item.toggleZero()
        XCTAssertEqual(item.displayCount, 0)
        XCTAssertTrue(item.isZeroed)
        XCTAssertEqual(item.savedValue, 7)

        item.toggleZero()
        XCTAssertEqual(item.displayCount, 7)
        XCTAssertFalse(item.isZeroed)
    }

    func testIncrementWhileZeroedCancelsRestore() {
        var item = CounterButtonItem(name: "Laps", displayCount: 3, allowsZeroingToggle: true)

        item.toggleZero() // zero -> 0 (saved 3)
        item.increment()  // 1, and no longer zeroed
        XCTAssertEqual(item.displayCount, 1)
        XCTAssertFalse(item.isZeroed)

        item.toggleZero() // zero again -> 0 (saved 1)
        XCTAssertEqual(item.displayCount, 0)
        XCTAssertEqual(item.savedValue, 1)
        XCTAssertTrue(item.isZeroed)

        item.toggleZero() // restore -> 1
        XCTAssertEqual(item.displayCount, 1)
        XCTAssertFalse(item.isZeroed)
    }
}
