import SwiftUI

struct LibraryView: View {
    let duas: [Dua]

    @State private var searchText = ""
    @State private var selectedCategory: DuaCategory?

    private var filteredDuas: [Dua] {
        duas.filter { dua in
            let matchesSearch = dua.matchesSearch(searchText)
            let matchesCategory = selectedCategory.map { dua.categories.contains($0) } ?? true
            return matchesSearch && matchesCategory
        }
    }

    private var featuredDua: Dua? {
        filteredDuas.first
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                hero
                searchAndFilters

                if let featuredDua {
                    FeaturedDuaCard(dua: featuredDua)
                }

                Text("Browse Duas")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(Color.themeInk)

                LazyVStack(spacing: 16) {
                    ForEach(filteredDuas) { dua in
                        NavigationLink {
                            DuaDetailView(dua: dua)
                        } label: {
                            DuaCardView(dua: dua)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(20)
        }
        .background(Color.themeCanvas.ignoresSafeArea())
        .navigationTitle("Dua Companion")
        .searchable(text: $searchText, prompt: "Search by title, meaning, or source")
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("A calm space for Quranic duas, well-being, heart purification, and help in sorrow.")
                .font(.system(size: 30, weight: .bold, design: .serif))
                .foregroundStyle(Color.white)

            Text("Keep the duas close, reflect on their meanings, and schedule reminders throughout your day.")
                .font(.body)
                .foregroundStyle(Color.white.opacity(0.86))
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [Color.themePrimary, Color.themeSecondary],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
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

private struct FeaturedDuaCard: View {
    let dua: Dua

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Featured Reflection", systemImage: "star.square.on.square")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Color.themePrimary)

            Text(dua.title)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Color.themeInk)

            Text(dua.arabic)
                .font(.system(size: 26, weight: .medium, design: .serif))
                .foregroundStyle(Color.themeInk)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: .infinity, alignment: .trailing)

            VStack(alignment: .leading, spacing: 5) {
                Text("বাংলা অর্থ")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.themePrimary)
                Text(dua.banglaTranslation)
                    .foregroundStyle(Color.themeInk)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text("English Meaning")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.themeMuted)
                Text(dua.translation)
                    .font(.body)
                    .foregroundStyle(Color.themeInk.opacity(0.88))
            }

            Text(dua.source)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Color.themeMuted)
        }
        .padding(20)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.themePrimary.opacity(0.12), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.04), radius: 14, x: 0, y: 6)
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
    }
}
