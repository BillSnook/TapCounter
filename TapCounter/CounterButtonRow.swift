//
//  CounterButtonRow.swift
//  TapCounter
//
//  The functional button itself: name + a prominent count. Gestures:
//    - tap:         increment
//    - triple tap:  decrement
//

import SwiftUI

struct CounterButtonRow: View {
    @Environment(CounterStore.self) private var store
    let item: CounterButtonItem

    @State private var isPressed = false

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.headline)
                    .lineLimit(1)
            }
            Spacer(minLength: 4)
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(item.displayCount)")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(item.displayCount)))
                    .animation(.snappy, value: item.displayCount)
                    .frame(minWidth: 72, alignment: .trailing)
                    .foregroundStyle(.primary)
                if item.resetsDaily {
                    Text("Today")
                        .font(.caption2)
                        .foregroundStyle(.primary)
                } else {
                    Text("Total")
                        .font(.caption2)
                        .foregroundStyle(.primary)
                }
            }
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.thinMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(.separator, lineWidth: 0.5)
        )
        .scaleEffect(isPressed ? 0.97 : 1)
        .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        // Order matters: SwiftUI disambiguates single vs. double tap when
        // both are attached to the same view.
        .onTapGesture(count: 1) {
            store.increment(id: item.id)
            bump()
        }
        .onTapGesture(count: 3) {   // Two taps causes too-rapid taps to be a decrement instead of two increments
            store.decrement(id: item.id)
            bump()
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(item.name), count \(item.displayCount)")
        .accessibilityHint("Tap to increment. Triple tap to decrement.")
    }

    private func bump() {
        withAnimation(.easeOut(duration: 0.08)) { isPressed = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            withAnimation(.easeOut(duration: 0.08)) { isPressed = false }
        }
    }
}

#Preview {
    List {
        CounterButtonRow(item: CounterButtonItem(name: "Pushups", displayCount: 12))
        CounterButtonRow(item: CounterButtonItem(name: "Laps", displayCount: 0))
    }
    .environment(CounterStore())
}

