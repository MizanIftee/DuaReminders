import SwiftUI

struct QuranicView: View {
    let duas: [Dua]

    private var quranicDuas: [Dua] {
        duas.filter(\.isQuranic)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Quranic Duas")
                        .font(.system(size: 32, weight: .bold, design: .serif))
                        .foregroundStyle(Color.themeInk)

                    Text("A dedicated collection of supplications explicitly mentioned in the Quran, with Arabic, translation, and gentle reflection.")
                        .foregroundStyle(Color.themeMuted)
                }

                ForEach(quranicDuas) { dua in
                    NavigationLink {
                        DuaDetailView(dua: dua)
                    } label: {
                        DuaCardView(dua: dua)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(20)
        }
        .background(Color.themeCanvas.ignoresSafeArea())
        .navigationTitle("Quran")
    }
}
