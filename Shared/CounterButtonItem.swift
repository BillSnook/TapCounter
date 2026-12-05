//
//  CounterButtonItem.swift
//  TapCounter (Shared)
//
//  A single user-created counter button: a name plus a count and timestamp, with
//  support for the "long press tap to zero / restore" alternating behavior.
//

import Foundation

let dateFormatter = DateFormatter()

func formatDate(_ thisDate: Date = Date())-> String {
//    dateFormatter.locale = Locale(identifier: "en_US")
    dateFormatter.setLocalizedDateFormatFromTemplate("EEE h:mm:SSSS")
    return dateFormatter.string(from: thisDate)
}

struct RemoteStatusMessage: Codable {
    private(set) var statusCode: Int
    private(set) var statusMessage: String
}

struct CounterButtonItem: Identifiable, Codable, Equatable, Hashable {
    private(set) var id: UUID
    private(set) var name: String
    private(set) var tapCount: Int
    private(set) var displayCount: Int
    private(set) var lastEventDate: Date = Date()   // When the count was last changed (inc/dec/zero-toggle).

    private(set) var events: [TapEvent] = []

    private(set) var resetsDaily: Bool = false          // If true, count starts over at 0 each day
    private(set) var allowsCountingDown: Bool = true    // If true, counting down is supported
    private(set) var allowsNegativeCounts: Bool = false // If true, counts can go below 0
    private(set) var allowsZeroingToggle: Bool = true   // If true, count resets to 0 or saved previous value

    private(set) var savedValue: Int = 0    // The count before the last "zero" toggle,
    private(set) var isZeroed: Bool = false // True while the button is showing a zeroed-out value.


    init(id: UUID = UUID(), name: String, tapCount: Int = 0, displayCount: Int = 0, resetsDaily: Bool = false, allowsCountingDown: Bool = false, allowsNegativeCounts: Bool = false, allowsZeroingToggle: Bool = false) {
        self.id = id
        self.name = name
        self.tapCount = tapCount
        self.displayCount = displayCount
        
        self.resetsDaily = resetsDaily
        self.allowsCountingDown = allowsCountingDown
        self.allowsNegativeCounts = allowsNegativeCounts
        self.allowsZeroingToggle = allowsZeroingToggle
    }

    /// Custom decoding so files and sync payloads written by older builds still load.
    /// Only `id` and `name` are required; any other missing key keeps its property default.
    /// Add new stored properties here with `decodeIfPresent` so they don't break decoding.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        tapCount = try container.decodeIfPresent(Int.self, forKey: .tapCount) ?? 0
        displayCount = try container.decodeIfPresent(Int.self, forKey: .displayCount) ?? 0

        // All stored properties are initialized at this point, so the defaults can be read from self.
        lastEventDate = try container.decodeIfPresent(Date.self, forKey: .lastEventDate) ?? lastEventDate
        events = try container.decodeIfPresent([TapEvent].self, forKey: .events) ?? events
        resetsDaily = try container.decodeIfPresent(Bool.self, forKey: .resetsDaily) ?? resetsDaily
        allowsCountingDown = try container.decodeIfPresent(Bool.self, forKey: .allowsCountingDown) ?? allowsCountingDown
        allowsNegativeCounts = try container.decodeIfPresent(Bool.self, forKey: .allowsNegativeCounts) ?? allowsNegativeCounts
        allowsZeroingToggle = try container.decodeIfPresent(Bool.self, forKey: .allowsZeroingToggle) ?? allowsZeroingToggle
        savedValue = try container.decodeIfPresent(Int.self, forKey: .savedValue) ?? savedValue
        isZeroed = try container.decodeIfPresent(Bool.self, forKey: .isZeroed) ?? isZeroed
    }

// MARK: - Cleanup events
    // Return true if any were removed due to age
    mutating func expiredEvents(_ retentionDays: Int = 6) -> Bool {
//        print("CounterButtonItem expiredEvents")
        guard !events.isEmpty else { return false }
        let cutoff = cutoffDate(retentionDays)
        let before = events.count
        var buttonEvents = events
        buttonEvents.removeAll { $0.timestamp < cutoff }
        print("  CounterButtonItem expiredEvents, button \(name) with \(before) tap events before, \(buttonEvents.count) after")
        guard buttonEvents.count != before else { return false }

        print("  CounterButtonItem expiredEvents, button \(name) with \(before - buttonEvents.count) tap events removed")
        events = buttonEvents
        return true
    }

    // Ensure new day starts at zero count if needed
    mutating func dailyReset(_ fromDate: Date = Date()) -> Bool {
        guard resetsDaily else { return false }
        let cutoff = cutoffDate(0, fromDate)  // A date at last midnight
                                    // If lastEventDate is before this date, we signal a daily reset is happening
        print("  CounterButtonItem dailyReset, cutoff is \(formatDate(cutoff)), lastEventDate is \(formatDate(lastEventDate)), \(lastEventDate < cutoff ? "" : "not ")before cutoff")
        guard lastEventDate < cutoff else { return false }

        displayCount = 0        // This if before the first tap of the day
        append(0, cutoff)       // Event marks that daily reset has occurred, uses last midnight as timestamp
        print("  CounterButtonItem dailyReset, reset button '\(name)' tap event count to 0")
        return true
    }

    func cutoffDate(_ daysAgo: Int = 7, _ fromDate: Date = Date()) -> Date {    // Return days ago midnight as Date
        let calendar = Calendar.current
        return calendar.date(byAdding: .day, value: -daysAgo, to: calendar.startOfDay(for: fromDate)) ?? Date()
    }

//  MARK: - Button editing
    mutating func update(name: String, tapCount: Int, displayCount: Int,
                         resetsDaily: Bool, allowsCountingDown: Bool,
                         allowsNegativeCounts: Bool, allowsZeroingToggle: Bool) {
        self.name = name
        self.tapCount = tapCount
        self.displayCount = displayCount

        self.resetsDaily = resetsDaily
        self.allowsCountingDown = allowsCountingDown
        self.allowsNegativeCounts = allowsNegativeCounts
        self.allowsZeroingToggle = allowsZeroingToggle
    }

    mutating func replaceEvents(_ newEventList: [TapEvent], _ newDisplayCount: Int, _ newLatestDate: Date) {
        self.events = newEventList
        self.displayCount = newDisplayCount
        self.lastEventDate = newLatestDate
    }

    mutating func append(_ eventCount: Int, _ newLastDate: Date = .now) {
        tapCount = eventCount
        let event = TapEvent(tapCount: tapCount, displayCount: displayCount, timestamp: newLastDate)
        self.lastEventDate = event.timestamp
        events.append(event)
    }

    //  MARK: - Tap responses
    /// Single tap: increments the count.
    mutating func increment() {
        isZeroed = false    // This cancels any toggle
        displayCount += 1
        append(1)
    }

    /// Triple tap: decrements the count.
    mutating func decrement() {
        if allowsCountingDown && (allowsNegativeCounts || displayCount > 0) {
            displayCount -= 1
            append(-1)
        }
    }

    /// Long press: alternates between zeroing the current value and
    /// restoring the value that was showing before it was zeroed.
    mutating func toggleZero() {
        guard allowsZeroingToggle else { return }
        if isZeroed {
            if savedValue != 0 {
                displayCount = savedValue
                tapCount = 0
                append(savedValue)
            }
            isZeroed = false
        } else {
            if displayCount != 0 {
                savedValue = displayCount
                tapCount = savedValue
                displayCount = 0
                append(-savedValue)
                isZeroed = true
            }
        }
    }
}
