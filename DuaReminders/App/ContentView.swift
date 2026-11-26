import SwiftUI

struct ContentView: View {
    private let duas = DuaLibrary.all

    var body: some View {
        TabView {
            NavigationStack {
                LibraryView(duas: duas)
            }
            .tabItem {
                Label("Library", systemImage: "books.vertical")
            }

            NavigationStack {
                QuranicView(duas: duas)
            }
            .tabItem {
                Label("Quran", systemImage: "sparkles.rectangle.stack")
            }

            NavigationStack {
                RemindersView(duas: duas)
            }
            .tabItem {
                Label("Reminders", systemImage: "bell.badge")
            }
        }
        .tint(Color.themePrimary)
        .task {
            await ReminderScheduler.shared.restoreSavedScheduleIfNeeded(duas: duas)
        }
    }
}

#Preview {
    ContentView()
}
