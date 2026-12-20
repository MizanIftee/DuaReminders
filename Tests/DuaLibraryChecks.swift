import Foundation

@main
enum DuaLibraryChecks {
    static func main() {
        let duas = DuaLibrary.all
        precondition(duas.count == 31, "An existing dua is missing")
        precondition(Set(duas.map(\.id)).count == duas.count, "Persistent dua IDs must be unique")
        precondition(duas.allSatisfy { !$0.id.isEmpty }, "Persistent IDs cannot be empty")
        precondition(duas.filter(\.isQuranic).count == 24)

        for dua in duas {
            precondition(!dua.arabic.isEmpty && !dua.translation.isEmpty, dua.title)
            precondition(dua.banglaTranslation.unicodeScalars.contains {
                (0x0980...0x09FF).contains($0.value)
            }, "Missing Bangla meaning: \(dua.title)")
            precondition(dua.isQuranic == dua.categories.contains(.quranic), dua.title)
            guard let url = dua.reference.url else {
                preconditionFailure("Missing source URL: \(dua.title)")
            }
            precondition(url.scheme == "https", dua.title)

            switch dua.reference {
            case let .quran(surah, banglaSurah, chapter, verses):
                precondition(!surah.isEmpty && !banglaSurah.isEmpty && !verses.isEmpty, dua.title)
                precondition((1...114).contains(chapter), dua.title)
                precondition(url.host == "quran.com", dua.title)
            case let .hadith(collection, book, number, _):
                precondition(!collection.isEmpty && !book.isEmpty && !number.isEmpty, dua.title)
                precondition(url.host == "sunnah.com", dua.title)
            }
        }

        let worry = duas.filter { $0.matchesSearch("দুশ্চিন্তা") }
        precondition(worry.count == 1 && worry[0].source.contains("6369"))
        precondition(duas.filter { $0.matchesSearch("আল-বাকারা") }.count == 3)
        precondition(duas.filter { $0.matchesSearch("bUKHARI") }.count == 1)
        precondition(duas.filter { $0.matchesSearch(" 2708a \n") }.count == 1)
        precondition(duas.allSatisfy { $0.matchesSearch("  \n") })
        precondition(!duas.contains { $0.matchesSearch("no-such-dua-12345") })

        let expansion = duas.first { $0.title == "Expand My Chest" }!
        precondition(expansion.reference.url?.path == "/20/25-26", "Verse range was lost")
        let selfReliance = duas.first { $0.title == "Do Not Leave Me to Myself" }!
        precondition(selfReliance.arabic.hasPrefix("يَا حَيُّ يَا قَيُّومُ"))
        precondition(selfReliance.reference.url?.path == "/urn/8449775")

        print("PASS: all 31 Bangla meanings, 24 Quran and 7 hadith references, source URLs, and multilingual search")
    }
}
