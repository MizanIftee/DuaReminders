import Foundation

@main
enum DuaLibraryChecks {
    static func main() {
        let duas = DuaLibrary.all
        precondition(duas.count == 60, "An existing or new dua is missing")
        precondition(duas.filter(\.isDailyUse).count == 59)
        precondition(Set(duas.map(\.id)).count == duas.count, "Persistent dua IDs must be unique")
        precondition(duas.allSatisfy { !$0.id.isEmpty }, "Persistent IDs cannot be empty")
        precondition(duas.filter(\.isQuranic).count == 33)
        precondition(duas.filter { !$0.isQuranic }.count == 27)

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
        precondition(worry.contains { $0.id == "remove-anxiety-and-sorrow" && $0.source.contains("6369") })
        precondition(duas.filter { $0.matchesSearch("আল-বাকারা") }.count == 6)
        precondition(duas.filter { $0.matchesSearch("bUKHARI") }.contains { $0.id == "remove-anxiety-and-sorrow" })
        precondition(duas.filter { $0.matchesSearch(" 2708a \n") }.count == 1)
        precondition(duas.allSatisfy { $0.matchesSearch("  \n") })
        precondition(!duas.contains { $0.matchesSearch("no-such-dua-12345") })

        let expansion = duas.first { $0.title == "Expand My Chest" }!
        precondition(expansion.reference.url?.path == "/20/25-26", "Verse range was lost")
        let selfReliance = duas.first { $0.title == "Do Not Leave Me to Myself" }!
        precondition(selfReliance.arabic.hasPrefix("يَا حَيُّ يَا قَيُّومُ"))
        precondition(selfReliance.reference.url?.path == "/urn/8449775")

        let originalIDs = [
            "mercy-and-direction", "expand-my-chest", "do-not-leave-me-to-myself", "remove-anxiety-and-sorrow",
            "only-you-we-worship", "when-pain-touches-me", "distress-of-yunus", "sufficient-for-us-is-allah",
            "pour-patience-upon-us", "our-lord-forgive-us", "good-in-this-world-and-next", "comfort-in-spouses-and-children",
            "increase-me-in-knowledge", "entrance-of-truth", "do-not-burden-us", "accept-from-us",
            "join-me-with-the-righteous", "forgive-parents-and-believers", "forgive-and-have-mercy", "goodness-to-be-grateful",
            "protect-us-from-hell", "refuge-in-perfect-words", "wellbeing-in-faith-and-body", "wellbeing-body-hearing-sight",
            "keep-my-heart-firm", "help-me-remember-and-worship", "guide-us-to-straight-path", "we-have-wronged-ourselves",
            "in-need-of-your-good", "have-mercy-on-my-parents", "decide-between-us-in-truth"
        ]
        precondition(Array(duas.prefix(originalIDs.count).map(\.id)) == originalIDs, "Existing bookmarks depend on unchanged IDs")

        let newSources = [
            "morning-by-your-leave": "/abudawud:5068", "evening-sovereignty-and-protection": "/muslim:2723a",
            "morning-evening-protection": "/abudawud:5088", "sayyid-al-istighfar": "/bukhari:6306",
            "beneficial-knowledge-and-provision": "/ibnmajah:925", "before-sleep-in-your-name": "/bukhari:6324",
            "before-sleep-entrust-my-soul": "/bukhari:6320", "before-sleep-protect-from-punishment": "/abudawud:5045",
            "after-waking-praise": "/bukhari:6324", "after-waking-health-and-remembrance": "/tirmidhi:3401",
            "guide-to-best-character": "/muslim:771a", "refuge-from-bad-character": "/tirmidhi:3591",
            "guidance-piety-contentment": "/muslim:2721a", "replace-what-the-giver-spends": "/bukhari:1442",
            "bless-the-family-of-abu-awfa": "/bukhari:1497", "blessing-for-those-who-feed-us": "/muslim:2042a",
            "remove-resentment-from-hearts": "/59/10", "make-us-submissive": "/2/128",
            "steadfast-in-prayer": "/14/40", "forgive-our-excesses": "/3/147",
            "surah-al-falaq": "/113/1-5", "surah-an-nas": "/114/1-6", "surah-al-ikhlas": "/112/1-4",
            "praise-by-the-number-of-creation": "/muslim:2726a", "ayatul-kursi": "/2/255",
            "al-baqarah-last-three-verses": "/2/284-286", "protection-from-peoples-harm": "/abudawud:1537",
            "remembrance-in-severe-distress": "/bukhari:6346", "preserve-blessings-and-wellbeing": "/muslim:2739"
        ]
        for (id, path) in newSources {
            let dua = duas.first { $0.id == id }!
            precondition(dua.reference.url?.path == path, "Incorrect reference for \(id)")
            precondition(!dua.transliteration.isEmpty && !dua.reflection.isEmpty)
        }
        for category: DuaCategory in [.morning, .evening, .beforeSleep, .afterSleep, .goodCharacter, .sadaqah] {
            precondition(duas.filter { $0.categories.contains(category) }.count >= 2, category.title)
        }
        for (query, category) in [("সকাল", DuaCategory.morning), ("সন্ধ্যা", .evening), ("ঘুমানোর আগে", .beforeSleep),
                                   ("ঘুম থেকে ওঠা", .afterSleep), ("চরিত্র", .goodCharacter), ("sadakah", .sadaqah)] {
            precondition(duas.filter { $0.matchesSearch(query) }.contains { $0.categories.contains(category) }, query)
        }
        precondition(duas.first { $0.id == "surah-al-falaq" }!.arabic.split(separator: "\n").count == 5)
        precondition(duas.first { $0.id == "surah-an-nas" }!.arabic.split(separator: "\n").count == 6)
        let ikhlas = duas.first { $0.id == "surah-al-ikhlas" }!
        precondition(ikhlas.arabic.split(separator: "\n").count == 4)
        precondition(ikhlas.usage == .quranRecitation && ikhlas.isDailyUse)
        precondition(duas.filter { $0.matchesSearch("surah ikhlas") }.map(\.id) == [ikhlas.id])
        precondition(duas.filter { $0.matchesSearch("bukhari 6306") }.map(\.id) == ["sayyid-al-istighfar"])
        precondition(Set([DuaCategory.morning, .evening, .beforeSleep]).isSubset(of: Set(ikhlas.categories)))
        for id in ["surah-al-ikhlas", "surah-al-falaq", "surah-an-nas"] {
            let surah = duas.first { $0.id == id }!
            precondition(surah.practiceReferences.count == 2)
            precondition(Set(surah.practiceReferences.compactMap { $0.url?.path }) == ["/abudawud:5082", "/bukhari:5017"])
        }
        let historical = duas.first { $0.id == "bless-the-family-of-abu-awfa" }!
        precondition(!historical.isDailyUse && historical.usage == .historicalExample && historical.contextNote != nil)
        precondition(historical.reference.url?.path == "/bukhari:1497", "The report remains accessible without claiming it is invalid")

        let praise = duas.first { $0.id == "praise-by-the-number-of-creation" }!
        precondition(praise.usage == .remembrance && praise.isDailyUse && !praise.isQuranic)
        precondition(praise.arabic.contains("عَدَدَ خَلْقِهِ") && praise.arabic.hasSuffix("وَمِدَادَ كَلِمَاتِهِ"))
        precondition(praise.contextNote!.contains("three times in the morning") && praise.contextNote!.contains("general remembrance"))
        for category: DuaCategory in [.morning, .evening] {
            precondition(DuaCollection.entries(for: category, in: duas).contains { $0.id == praise.id })
        }
        precondition(duas.filter { $0.matchesSearch("subhanallahi khalqihi") }.map(\.id) == [praise.id])

        let kursi = duas.first { $0.id == "ayatul-kursi" }!
        let lastThree = duas.first { $0.id == "al-baqarah-last-three-verses" }!
        for entry in [kursi, lastThree] {
            precondition(entry.usage == .quranRecitation && entry.categories.contains(.beforeSleep))
            precondition(!entry.categories.contains(.morning) && !entry.categories.contains(.evening))
            precondition(DuaCollection.entries(for: .beforeSleep, in: duas).contains { $0.id == entry.id })
        }
        precondition(kursi.arabic.hasPrefix("اللَّهُ لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ"))
        precondition(kursi.arabic.hasSuffix("وَهُوَ الْعَلِيُّ الْعَظِيمُ"))
        precondition(kursi.practiceReferences.compactMap { $0.url?.path } == ["/bukhari:2311"])
        let verses = lastThree.arabic.components(separatedBy: "\n\n")
        precondition(verses.count == 3)
        for (verse, marker) in zip(verses, ["﴿٢٨٤﴾", "﴿٢٨٥﴾", "﴿٢٨٦﴾"]) {
            precondition(verse.hasSuffix(marker), "Every final verse must be complete and numbered")
        }
        precondition(verses[2].contains("أَنْتَ مَوْلَانَا فَانْصُرْنَا"), "Include all of 2:286, not just its familiar supplication excerpt")
        for text in [lastThree.translation, lastThree.banglaTranslation, lastThree.transliteration] {
            precondition(text.components(separatedBy: "\n\n").count == 3)
        }
        precondition(lastThree.practiceReferences.compactMap { $0.url?.path } == ["/bukhari:5009"])
        precondition(lastThree.contextNote!.contains("last TWO verses (2:285-286)"))

        let fearIDs: Set<String> = ["remove-anxiety-and-sorrow", "distress-of-yunus", "sufficient-for-us-is-allah",
                                    "in-need-of-your-good", "protection-from-peoples-harm",
                                    "remembrance-in-severe-distress", "preserve-blessings-and-wellbeing"]
        let fear = DuaCollection.entries(for: .fearDistress, in: duas)
        precondition(fear.count == 7 && Set(fear.map(\.id)) == fearIDs)
        for query in ["fear", "future", "distress", "ভয়", "ভবিষ্যৎ"] {
            precondition(fear.allSatisfy { $0.matchesSearch(query) }, query)
        }
        precondition(duas.first { $0.id == "remembrance-in-severe-distress" }!.arabic.hasPrefix("لَا إِلَهَ إِلَّا اللَّهُ الْعَظِيمُ الْحَلِيمُ"))
        print("PASS: 59 daily-use entries plus one historical report; complete morning dhikr, bedtime verses and context, seven Fear & Distress entries, source references, stable IDs, and multilingual search")
    }
}
