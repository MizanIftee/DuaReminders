import SwiftUI

struct BookmarksView: View {
    let duas: [Dua]

    @Environment(DuaActivityStore.self) private var activityStore
    @State private var searchText = ""

    private var bookmarks: [Dua] { activityStore.bookmarks(in: duas) }
    private var filteredDuas: [Dua] { bookmarks.filter { $0.matchesSearch(searchText) } }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 16) {
                if bookmarks.isEmpty {
                    ContentUnavailableView("No Bookmarks Yet", systemImage: "bookmark")
                        .frame(maxWidth: .infinity, minHeight: 320)
                } else if filteredDuas.isEmpty {
                    ContentUnavailableView("No Matching Bookmarks", systemImage: "magnifyingglass")
                        .frame(maxWidth: .infinity, minHeight: 320)
                } else {
                    ForEach(filteredDuas) { dua in
                        DuaLibraryRow(
                            dua: dua,
                            openedFromSearch: !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                        )
                    }
                }
            }
            .padding(20)
        }
        .background(Color.themeCanvas.ignoresSafeArea())
        .navigationTitle("Bookmarks")
        .searchable(text: $searchText, prompt: "Search bookmarks")
    }
}
