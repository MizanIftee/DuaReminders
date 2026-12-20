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

    var source: String { reference.citation }

    var isQuranic: Bool {
        if case .quran = reference { return true }
        return false
    }

    func matchesSearch(_ text: String) -> Bool {
        let query = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return query.isEmpty || [title, arabic, transliteration, translation, banglaTranslation, source, reference.detail]
            .contains { $0.localizedCaseInsensitiveContains(query) }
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
