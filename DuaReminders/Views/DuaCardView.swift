import SwiftUI

struct DuaCardView: View {
    let dua: Dua

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(dua.title)
                    .font(.headline)
                    .foregroundStyle(Color.themeInk)

                Spacer()

                if let category = dua.categories.first {
                    Label(category.title, systemImage: category.symbol)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(category.tint)
                }
            }

            Text(dua.arabic)
                .font(.system(size: 24, weight: .medium, design: .serif))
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
}
