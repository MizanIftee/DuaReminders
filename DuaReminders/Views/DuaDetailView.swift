import SwiftUI

struct DuaDetailView: View {
    let dua: Dua
    var openedFromSearch = false

    @Environment(DuaActivityStore.self) private var activityStore
    @State private var recordedRead = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(dua.title)
                        .font(.system(size: 32, weight: .bold, design: .serif))
                        .foregroundStyle(Color.themeInk)

                    Text(dua.source)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.themePrimary)

                    Text(dua.reference.detail)
                        .font(.subheadline)
                        .foregroundStyle(Color.themeMuted)

                    if let url = dua.reference.url {
                        Link(destination: url) {
                            Label(dua.reference.linkTitle, systemImage: "arrow.up.right.square")
                        }
                        .font(.subheadline)
                    }
                }

                categoryRow

                detailCard(title: "Arabic") {
                    Text(dua.arabic)
                        .font(.system(size: 30, weight: .medium, design: .serif))
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .multilineTextAlignment(.trailing)
                }

                detailCard(title: "Transliteration") {
                    Text(dua.transliteration)
                        .italic()
                }

                detailCard(title: "বাংলা অর্থ") {
                    Text(dua.banglaTranslation)
                        .lineSpacing(5)
                        .fixedSize(horizontal: false, vertical: true)
                }

                detailCard(title: "English Meaning") {
                    Text(dua.translation)
                }

                detailCard(title: "Reflection") {
                    Text(dua.reflection)
                }
            }
            .textSelection(.enabled)
            .padding(20)
        }
        .background(Color.themeCanvas.ignoresSafeArea())
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                BookmarkButton(dua: dua)
            }
        }
        .onAppear {
            guard !recordedRead else { return }
            activityStore.recordRead(dua, fromSearch: openedFromSearch)
            recordedRead = true
        }
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private var categoryRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(dua.categories) { category in
                    Label(category.title, systemImage: category.symbol)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(category.tint)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(category.tint.opacity(0.12))
                        .clipShape(Capsule())
                }
            }
        }
    }

    private func detailCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
                .foregroundStyle(Color.themePrimary)
            content()
                .foregroundStyle(Color.themeInk)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}
