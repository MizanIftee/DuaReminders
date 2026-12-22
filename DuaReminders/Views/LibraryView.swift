import SwiftUI

struct LibraryView: View {
    let duas: [Dua]

    @Environment(DuaActivityStore.self) private var activityStore
    @State private var searchText = ""
    @State private var selectedCategory: DuaCategory?
    @State private var sortOrder: DuaSortOrder = .recommended
    @State private var confirmsHistoryReset = false

    init(duas: [Dua], initialCategory: DuaCategory? = nil) {
        self.duas = duas
        _selectedCategory = State(initialValue: initialCategory)
    }

    private var isSearching: Bool {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var filteredDuas: [Dua] {
        let collection = selectedCategory.map { DuaCollection.entries(for: $0, in: duas) } ?? duas
        return activityStore.sorted(collection.filter { dua in
            let matchesSearch = dua.matchesSearch(searchText)
            let matchesCategory = selectedCategory.map { dua.categories.contains($0) } ?? true
            return dua.isDailyUse && matchesSearch && matchesCategory
        }, by: sortOrder)
    }

    private var suggestions: [Dua] {
        isSearching || selectedCategory != nil ? [] : activityStore.suggestions(in: duas)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if !suggestions.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Your Go-To Duas")
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(Color.themeInk)

                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 240), alignment: .top)], spacing: 10) {
                            ForEach(suggestions) { dua in
                                DuaLibraryRow(dua: dua, compact: true)
                            }
                        }
                    }

                    Divider()
                }

                searchAndFilters

                HStack(alignment: .firstTextBaseline) {
                    Text(isSearching ? "Search Results" : "Browse Duas")
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(Color.themeInk)
                    Spacer()
                    Text("\(filteredDuas.count)")
                        .monospacedDigit()
                        .foregroundStyle(Color.themeMuted)
                }

                if filteredDuas.isEmpty {
                    ContentUnavailableView("No Matching Duas", systemImage: "magnifyingglass")
                } else {
                    LazyVStack(spacing: 16) {
                        ForEach(filteredDuas) { dua in
                            DuaLibraryRow(dua: dua, openedFromSearch: isSearching)
                        }
                    }
                }
            }
            .padding(20)
        }
        .background(Color.themeCanvas.ignoresSafeArea())
        .navigationTitle(selectedCategory.map { $0.title.hasSuffix("Duas") ? $0.title : "\($0.title) Duas" } ?? "Dua Companion")
        .searchable(text: $searchText, prompt: "Search by title, meaning, or source")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Picker("Sort Duas", selection: $sortOrder) {
                        ForEach(DuaSortOrder.allCases) { order in
                            Text(order.rawValue).tag(order)
                        }
                    }
                    Divider()
                    Button("Clear Reading History...", systemImage: "clock.arrow.circlepath", role: .destructive) {
                        confirmsHistoryReset = true
                    }
                    .disabled(!activityStore.isAvailable || !activityStore.hasReadingHistory)
                } label: {
                    Image(systemName: "arrow.up.arrow.down")
                }
                .help("Sort duas and manage reading history")
                .accessibilityLabel("Sort duas and manage reading history")
            }
        }
        .confirmationDialog("Clear reading history?", isPresented: $confirmsHistoryReset, titleVisibility: .visible) {
            Button("Clear History", role: .destructive) {
                activityStore.clearReadingHistory()
            }
        } message: {
            Text("Your bookmarks will be kept.")
        }
    }

    private var searchAndFilters: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                FilterChip(
                    title: "All",
                    symbol: "square.grid.2x2",
                    isSelected: selectedCategory == nil,
                    tint: .themePrimary
                ) {
                    selectedCategory = nil
                }

                ForEach(DuaCategory.allCases) { category in
                    FilterChip(
                        title: category.title,
                        symbol: category.symbol,
                        isSelected: selectedCategory == category,
                        tint: category.tint
                    ) {
                        selectedCategory = category
                    }
                }
            }
        }
    }
}

private struct FilterChip: View {
    let title: String
    let symbol: String
    let isSelected: Bool
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(isSelected ? Color.white : tint)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(isSelected ? tint : tint.opacity(0.12))
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
