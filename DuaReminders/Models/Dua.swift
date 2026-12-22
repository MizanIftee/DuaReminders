import Foundation

struct Dua: Identifiable, Hashable {
    let id: String
    let title: String
    let arabic: String
    let transliteration: String
    let translation: String
    let banglaTranslation: String
    let reference: DuaReference
    let categories: [DuaCategory]
    let reflection: String
    var usage: DuaUsage = .supplication
    var practiceReferences: [DuaReference] = []
    var contextNote: String? = nil

    var isDailyUse: Bool { usage != .historicalExample }

    var source: String { reference.citation }

    var isQuranic: Bool {
        if case .quran = reference { return true }
        return false
    }

    func matchesSearch(_ text: String) -> Bool {
        let query = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let fields = [title, arabic, transliteration, translation, banglaTranslation, source, reference.detail]
            + categories.flatMap { [$0.title] + $0.searchKeywords }
            + practiceReferences.flatMap { [$0.citation, $0.detail] }
        return query.split(whereSeparator: \.isWhitespace).allSatisfy { word in
            fields.contains { $0.localizedCaseInsensitiveContains(String(word)) }
        }
    }
}

enum DuaUsage: String, Hashable {
    case supplication
    case remembrance
    case quranRecitation
    case historicalExample

    var title: String {
        switch self {
        case .supplication: return "Supplication"
        case .remembrance: return "Remembrance"
        case .quranRecitation: return "Quran Recitation"
        case .historicalExample: return "Historical Report"
        }
    }
}

enum DuaCollection {
    static func entries(for category: DuaCategory, in duas: [Dua]) -> [Dua] {
        let entries = duas.filter { $0.isDailyUse && $0.categories.contains(category) }
        guard [.morning, .evening, .beforeSleep].contains(category) else { return entries }
        return entries.enumerated().sorted { left, right in
            let a = left.element, b = right.element
            if (a.usage == .quranRecitation) != (b.usage == .quranRecitation) { return a.usage == .quranRecitation }
            if a.usage == .quranRecitation, b.usage == .quranRecitation,
               case let .quran(_, _, chapterA, _) = a.reference,
               case let .quran(_, _, chapterB, _) = b.reference, chapterA != chapterB { return chapterA < chapterB }
            return left.offset < right.offset
        }.map(\.element)
    }
}

struct DuaDestination: Hashable {
    let duaID: String
    var fromSearch = false
}

enum DuaReference: Hashable {
    case quran(surah: String, banglaSurah: String, chapter: Int, verses: String)
    case hadith(collection: String, book: String, number: String, path: String)

    var citation: String {
        switch self {
        case let .quran(surah, _, chapter, verses):
            return "Quran \(chapter):\(verses) | Surah \(surah)"
        case let .hadith(collection, _, number, _):
            return "\(collection) | Hadith \(number)"
        }
    }

    var detail: String {
        switch self {
        case let .quran(_, banglaSurah, chapter, verses):
            return "সূরা \(banglaSurah) | সূরা নম্বর: \(chapter), আয়াত: \(verses)"
        case let .hadith(_, book, _, _):
            return "Book: \(book)"
        }
    }

    var url: URL? {
        switch self {
        case let .quran(_, _, chapter, verses):
            return URL(string: "https://quran.com/\(chapter)/\(verses)")
        case let .hadith(_, _, _, path):
            return URL(string: "https://sunnah.com/\(path)")
        }
    }

    var linkTitle: String {
        switch self {
        case .quran: return "Read on Quran.com"
        case .hadith: return "Read on Sunnah.com"
        }
    }
}
