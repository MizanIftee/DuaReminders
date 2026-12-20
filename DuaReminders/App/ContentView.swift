import SwiftUI

struct ContentView: View {
    private let duas = DuaLibrary.all
    @State private var activityStore = DuaActivityStore.shared

    var body: some View {
        TabView {
            navigation {
                LibraryView(duas: duas)
            }
            .tabItem {
                Label("Library", systemImage: "books.vertical")
            }

            navigation {
                BookmarksView(duas: duas)
            }
            .tabItem {
                Label("Bookmarks", systemImage: "bookmark")
            }

            navigation {
                QuranicView(duas: duas)
            }
            .tabItem {
                Label("Quran", systemImage: "sparkles.rectangle.stack")
            }

            navigation {
                RemindersView(duas: duas)
            }
            .tabItem {
                Label("Reminders", systemImage: "bell.badge")
            }
        }
        .environment(activityStore)
        .tint(Color.themePrimary)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if let error = activityStore.storageError {
                HStack(spacing: 12) {
                    Label(error, systemImage: "exclamationmark.triangle")
                        .font(.callout)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Button {
                        activityStore.reload()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .frame(width: 32, height: 32)
                    }
                    .help("Retry loading your saved library")
                    .accessibilityLabel("Retry loading your saved library")
                }
                .padding(12)
                .background(.regularMaterial)
            }
        }
        .task {
            await ReminderScheduler.shared.restoreSavedScheduleIfNeeded(duas: duas)
        }
    }

    private func navigation<Root: View>(@ViewBuilder _ root: () -> Root) -> some View {
        NavigationStack {
            root()
                .navigationDestination(for: DuaDestination.self) { destination in
                    if let dua = duas.first(where: { $0.id == destination.duaID }) {
                        DuaDetailView(dua: dua, openedFromSearch: destination.fromSearch)
                    }
                }
        }
    }
}

#Preview {
    ContentView()
}
