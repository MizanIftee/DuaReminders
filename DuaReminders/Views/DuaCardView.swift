import SwiftUI

struct DuaCardView: View {
    let dua: Dua
    var reservesBookmarkSpace = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    title
                        .fixedSize()
                    Spacer()
                    category
                        .fixedSize()
                }

                VStack(alignment: .leading, spacing: 6) {
                    title
                    category
                }
            }
            .frame(minHeight: reservesBookmarkSpace ? 32 : 0, alignment: .leading)
            .padding(.trailing, reservesBookmarkSpace ? 40 : 0)

            if !dua.isDailyUse {
                Label("Historical Report", systemImage: "info.circle")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color.themeMuted)
            }

            Text(dua.arabic)
                .font(.system(size: 24, weight: .medium, design: .serif))
                .foregroundStyle(Color.themeInk)
                .lineLimit(dua.usage == .quranRecitation ? 4 : nil)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: .infinity, alignment: .trailing)

            VStack(alignment: .leading, spacing: 5) {
                Text("বাংলা অর্থ")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.themePrimary)
                Text(dua.banglaTranslation)
                    .foregroundStyle(Color.themeInk)
                    .lineSpacing(4)
                    .lineLimit(dua.usage == .quranRecitation ? 3 : nil)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text("English Meaning")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.themeMuted)
                Text(dua.translation)
                    .foregroundStyle(Color.themeInk.opacity(0.88))
                    .lineLimit(3)
            }

            Text(dua.source)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Color.themeMuted)
        }
        .padding(18)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.themePrimary.opacity(0.08), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.04), radius: 14, x: 0, y: 6)
    }

    private var title: some View {
        Text(dua.title)
            .font(.headline)
            .foregroundStyle(Color.themeInk)
            .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private var category: some View {
        if let category = dua.categories.first {
            Label(category.title, systemImage: category.symbol)
                .font(.caption.weight(.semibold))
                .foregroundStyle(category.tint)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct DuaLibraryRow: View {
    let dua: Dua
    var openedFromSearch = false
    var compact = false

    @Environment(DuaActivityStore.self) private var activityStore

    var body: some View {
        ZStack(alignment: .topTrailing) {
            NavigationLink(value: DuaDestination(duaID: dua.id, fromSearch: openedFromSearch)) {
                if compact {
                    quickAccessCard
                } else {
                    DuaCardView(dua: dua, reservesBookmarkSpace: true)
                }
            }
            .buttonStyle(.plain)

            // Keep the bookmark action outside the navigation link.
            BookmarkButton(dua: dua)
                .padding(compact ? 6 : 12)
        }
    }

    private var quickAccessCard: some View {
        let activity = activityStore.activity(for: dua)
        return VStack(alignment: .leading, spacing: 6) {
            Text(dua.title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.themeInk)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 24, alignment: .leading)
                .padding(.trailing, 32)

            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(dua.source)
                    .font(.caption)
                    .foregroundStyle(Color.themeMuted)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 0)
                if activity.readCount > 0 {
                    Label("\(activity.readCount)", systemImage: "clock")
                        .font(.caption)
                        .foregroundStyle(Color.themePrimary)
                        .fixedSize()
                        .help("\(activity.readCount) read\(activity.readCount == 1 ? "" : "s")")
                        .accessibilityLabel("\(activity.readCount) read\(activity.readCount == 1 ? "" : "s")")
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 76, alignment: .topLeading)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.themePrimary.opacity(0.15)))
        .contentShape(Rectangle())
    }
}

struct BookmarkButton: View {
    let dua: Dua
    @Environment(DuaActivityStore.self) private var activityStore

    private var isBookmarked: Bool { activityStore.activity(for: dua).isBookmarked }
    private var actionTitle: String { isBookmarked ? "Remove bookmark" : "Bookmark dua" }

    var body: some View {
        Button {
            activityStore.toggleBookmark(dua)
        } label: {
            Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Color.themePrimary)
                .frame(width: 32, height: 32)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(actionTitle)
        .accessibilityLabel("\(actionTitle): \(dua.title)")
        .accessibilityValue(isBookmarked ? "Bookmarked" : "Not bookmarked")
        .disabled(!activityStore.isAvailable)
    }
}
