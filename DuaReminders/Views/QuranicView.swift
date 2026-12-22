import SwiftUI

struct QuranicView: View {
    let duas: [Dua]

    private var quranicDuas: [Dua] {
        DuaCollection.entries(for: .quranic, in: duas)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Quranic Duas & Recitations")
                        .font(.system(size: 32, weight: .bold, design: .serif))
                        .foregroundStyle(Color.themeInk)

                    Text("A dedicated collection of supplications explicitly mentioned in the Quran, with Arabic, translation, and gentle reflection.")
                        .foregroundStyle(Color.themeMuted)
                }

                ForEach(quranicDuas) { dua in
                    DuaLibraryRow(dua: dua)
                }
            }
            .padding(20)
        }
        .background(Color.themeCanvas.ignoresSafeArea())
        .navigationTitle("Quran")
    }
}
