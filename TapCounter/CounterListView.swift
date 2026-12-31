//
//  CounterListView.swift
//  TapCounter
//
//  The list of created functional buttons, plus entry points for the
//  button creator/editor. Lives in its own "Counters" tab; see ContentView.
//

import SwiftUI

struct CounterListView: View {
    @Environment(CounterStore.self) private var store

    @State private var isPresentingNewButtonEditor = false
    @State private var editingItem: CounterButtonItem?

    var body: some View {
        NavigationStack {
            // Toolbar and sheets live outside the if/else so the + button
            // is available in the empty state too.
            Group {
                if store.buttons.isEmpty {
                    ContentUnavailableView(
                        "No Buttons Yet",
                        systemImage: "hand.tap",
                        description: Text("Tap the + button to create your first counter.")
                    )
                } else {
                    List {
                        Section {
                            ForEach(store.buttons) { item in
                                CounterButtonRow(item: item)
                                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                                    .swipeActions(edge: .trailing) {
                                        Button(role: .destructive) {
                                            delete(item.id)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                                    .swipeActions(edge: .leading) {
                                        Button {
                                            editingItem = item
                                        } label: {
                                            Label("Edit", systemImage: "pencil")
                                        }
                                        .tint(.blue)
                                    }
                            }
//                           .frame(maxWidth: 340)
                            .onMove { source, destination in
                                store.moveButtons(from: source, to: destination)
                            }
                        } footer: {
                            Text("Tap to count up. Triple tap to count down, if enabled. Swipe right to edit. Swipe left to delete. Long press to re-order list.")
                        }
 //                       .frame(maxWidth: 400)
                    }
                }
            }
            .navigationTitle("Tap Counter")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
//                    if store.buttons.count > 1 {    // Only change order of (move) buttons if more than 1
//                        EditButton()
//                    }
                    Button {
                        print("New button")
                    } label: {
                        Label("Print", systemImage: "info")
                    }
                    .tint(.blue)
}
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        isPresentingNewButtonEditor = true
                    } label: {
                        Label("Add Button", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $isPresentingNewButtonEditor) {
                ButtonEditorView(item: nil)
            }
            .sheet(item: $editingItem) { item in
                ButtonEditorView(item: item)
            }
        }
    }


    init() {
        print("CounterListView init")
    }

    private func delete(_ id: UUID) {
        if let index = store.matchButton( id ) {
            store.deleteButtons(at: IndexSet(integer: index))
        }
    }
}

#Preview {
    CounterListView()
        .environment(CounterStore())
}
