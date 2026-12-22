import SwiftUI

struct ContentView: View {
    private let duas = DuaLibrary.all
    @State private var activityStore = DuaActivityStore.shared
    @StateObject private var reminderNavigation = ReminderNavigation.shared
    @State private var selectedTab = 0
    @State private var libraryPath = NavigationPath()
    @State private var libraryRevision = UUID()

    var body: some View {
        TabView(selection: $selectedTab) {
            navigation(path: $libraryPath) {
                LibraryView(duas: duas)
                    .id(libraryRevision)
            }
            .tabItem {
                Label("Library", systemImage: "books.vertical")
            }
            .tag(0)

            navigation {
                BookmarksView(duas: duas)
            }
            .tabItem {
                Label("Bookmarks", systemImage: "bookmark")
            }
            .tag(1)

            navigation {
                QuranicView(duas: duas)
            }
            .tabItem {
                Label("Quran", systemImage: "sparkles.rectangle.stack")
            }
            .tag(2)

            navigation {
                RemindersView(duas: duas)
            }
            .tabItem {
                Label("Reminders", systemImage: "bell.badge")
            }
            .tag(3)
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
        .onChange(of: reminderNavigation.destination, initial: true) { _, destination in
            guard let destination, reminderNavigation.destination == destination else { return }
            selectedTab = 0
            libraryPath = NavigationPath()
            switch destination {
            case .library: libraryRevision = UUID()
            case let .category(category): libraryPath.append(category)
            case let .dua(id):
                if duas.contains(where: { $0.id == id }) { libraryPath.append(DuaDestination(duaID: id)) }
            }
            reminderNavigation.destination = nil
        }
    }

    @ViewBuilder
    private func navigation<Root: View>(path: Binding<NavigationPath>? = nil, @ViewBuilder _ root: () -> Root) -> some View {
        if let path {
            NavigationStack(path: path) { destinations(root()) }
        } else {
            NavigationStack { destinations(root()) }
        }
    }

    private func destinations<Root: View>(_ root: Root) -> some View {
        root
            .navigationDestination(for: DuaDestination.self) { destination in
                if let dua = duas.first(where: { $0.id == destination.duaID }) {
                    DuaDetailView(dua: dua, openedFromSearch: destination.fromSearch)
                }
            }
            .navigationDestination(for: DuaCategory.self) { category in
                LibraryView(duas: duas, initialCategory: category)
            }
    }
}

#Preview {
    ContentView()
}
