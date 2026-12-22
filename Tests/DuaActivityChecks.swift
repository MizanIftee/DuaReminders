import Foundation
import SQLite3

@main
enum DuaActivityChecks {
    @MainActor
    static func main() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("dua-activity-checks-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appendingPathComponent("library.sqlite3")
        let store = DuaActivityStore(databaseURL: url)
        let duas = DuaLibrary.all
        let a = duas[0], b = duas[1], c = duas[2], d = duas[3]
        let first = Date(timeIntervalSince1970: 1_800_000_000)
        let later = first.addingTimeInterval(60)

        precondition(store.isAvailable && store.storageError == nil)
        precondition(store.activities.isEmpty && store.bookmarks(in: duas).isEmpty)
        precondition(store.suggestions(in: duas).isEmpty)
        precondition(store.sorted(duas, by: .recommended).map(\.id) == duas.map(\.id), "First launch must keep the original library order")
        precondition(a.id == "mercy-and-direction" && b.id == "expand-my-chest", "Never rename published persistence IDs")

        store.toggleBookmark(a, at: first)
        precondition(store.activity(for: a).isBookmarked)
        precondition(store.activity(for: a).bookmarkedAt == first)
        precondition(store.activity(for: a).readCount == 0, "Bookmarking is not a read")
        store.toggleBookmark(d, at: later)
        precondition(store.bookmarks(in: duas).map(\.id) == [d.id, a.id], "Newest bookmarks appear first")
        precondition(store.suggestions(in: duas).map(\.id) == [d.id, a.id])

        let reopened = DuaActivityStore(databaseURL: url)
        precondition(reopened.activities == store.activities, "Bookmarks must survive reopening the database")
        reopened.toggleBookmark(a)
        precondition(!reopened.activity(for: a).isBookmarked && reopened.activity(for: a).bookmarkedAt == nil)
        store.reload()
        precondition(!store.activity(for: a).isBookmarked)

        store.recordRead(b, at: first)
        store.recordRead(c, fromSearch: true, at: first)
        precondition(store.activity(for: b).readCount == 1 && store.activity(for: b).searchOpenCount == 0)
        precondition(store.activity(for: c).readCount == 1 && store.activity(for: c).searchOpenCount == 1)
        precondition(store.sorted([b, c], by: .recommended).map(\.id) == [c.id, b.id], "A result actively opened from search has extra interest weight")
        store.recordRead(b, at: later)
        precondition(store.sorted([b, c], by: .mostRead).first?.id == b.id)
        precondition(store.sorted([c, b], by: .recentlyRead).first?.id == b.id)
        precondition(store.sorted(duas, by: .recommended).first?.id == d.id, "Explicit bookmarks take priority over inferred interest")
        precondition(store.suggestions(in: duas).count == 3)
        precondition(store.suggestions(in: duas, limit: 1).count == 1)
        precondition(store.suggestions(in: duas, limit: -1).isEmpty)

        let beforeSearch = store.activities
        _ = duas.filter { $0.matchesSearch("Allah") }
        _ = store.sorted(duas.filter { $0.matchesSearch("no-such-dua") }, by: .recommended)
        precondition(store.activities == beforeSearch, "Typing or rendering search results must not count as reading")

        let renamed = Dua(id: c.id, title: "An updated title", arabic: c.arabic, transliteration: c.transliteration,
                          translation: c.translation, banglaTranslation: c.banglaTranslation, reference: c.reference,
                          categories: c.categories, reflection: c.reflection)
        precondition(store.activity(for: renamed) == store.activity(for: c), "Wording changes must not lose history")
        let unknown = Dua(id: "reader's-dua", title: c.title, arabic: c.arabic, transliteration: c.transliteration,
                          translation: c.translation, banglaTranslation: c.banglaTranslation, reference: c.reference,
                          categories: c.categories, reflection: c.reflection)
        store.toggleBookmark(unknown)
        precondition(store.activity(for: unknown).isBookmarked, "IDs must be bound as SQL values")
        precondition(!store.bookmarks(in: duas).contains { $0.id == unknown.id }, "Unknown catalog entries must not appear in the UI")

        // A stale window's write must not replace another window's counters or bookmark state.
        reopened.recordRead(b, fromSearch: true, at: later)
        store.reload()
        precondition(store.activity(for: b).readCount == 3 && store.activity(for: b).searchOpenCount == 1)
        precondition(store.activity(for: d).isBookmarked)
        let alphabetical = store.sorted(duas, by: .title)
        precondition(zip(alphabetical, alphabetical.dropFirst()).allSatisfy {
            $0.title.localizedStandardCompare($1.title) != .orderedDescending
        })

        let saved = store.activities
        try sql("CREATE TRIGGER reject_update BEFORE UPDATE ON dua_activity BEGIN SELECT RAISE(ABORT, 'test write failure'); END", at: url)
        store.toggleBookmark(d)
        precondition(store.activities == saved && store.storageError != nil, "A failed write must not show an unsaved bookmark state")
        precondition(DuaActivityStore(databaseURL: url).activities == saved)
        try sql("DROP TRIGGER reject_update", at: url)
        store.reload()
        precondition(store.storageError == nil)

        try sql("CREATE TRIGGER reject_delete BEFORE DELETE ON dua_activity BEGIN SELECT RAISE(ABORT, 'test rollback'); END", at: url)
        store.clearReadingHistory()
        precondition(store.activities == saved && store.storageError != nil)
        precondition(DuaActivityStore(databaseURL: url).activities == saved, "A failed history reset must roll back all counter updates")
        try sql("DROP TRIGGER reject_delete", at: url)
        store.clearReadingHistory()
        precondition(store.storageError == nil && !store.hasReadingHistory)
        precondition(store.activity(for: d).isBookmarked && store.activity(for: d).bookmarkedAt == later)
        precondition(store.activities.values.allSatisfy { $0.readCount == 0 && $0.searchOpenCount == 0 && $0.lastReadAt == nil })
        precondition(store.activities.values.allSatisfy(\.isBookmarked), "Reset must remove unbookmarked history")
        precondition(DuaActivityStore(databaseURL: url).activities == store.activities)
        precondition(DuaActivityStore(databaseURL: folder.appendingPathComponent("separate.sqlite3")).activities.isEmpty)

        let historical = duas.first { $0.id == "bless-the-family-of-abu-awfa" }!
        store.toggleBookmark(historical)
        store.recordRead(historical)
        precondition(store.bookmarks(in: duas).contains { $0.id == historical.id }, "Historical bookmarks must not be deleted")
        precondition(!store.suggestions(in: duas).contains { $0.id == historical.id }, "Historical examples must not be recommended as daily practice")

        let blockedParent = folder.appendingPathComponent("not-a-directory")
        try Data("blocked".utf8).write(to: blockedParent)
        let failed = DuaActivityStore(databaseURL: blockedParent.appendingPathComponent("library.sqlite3"))
        precondition(!failed.isAvailable && failed.storageError != nil)
        failed.toggleBookmark(a)
        precondition(!failed.activity(for: a).isBookmarked)

        let corruptURL = folder.appendingPathComponent("corrupt.sqlite3")
        try Data("not a database".utf8).write(to: corruptURL)
        let corrupt = DuaActivityStore(databaseURL: corruptURL)
        precondition(!corrupt.isAvailable && corrupt.storageError != nil)
        let corruptContents = try Data(contentsOf: corruptURL)
        precondition(corruptContents == Data("not a database".utf8), "Never overwrite an unreadable database")

        let futureURL = folder.appendingPathComponent("future.sqlite3")
        try sql("PRAGMA user_version = 2; CREATE TABLE future_data (value TEXT); INSERT INTO future_data VALUES ('kept')", at: futureURL)
        let future = DuaActivityStore(databaseURL: futureURL)
        precondition(!future.isAvailable && future.storageError != nil, "An older app must not change an unknown newer schema")
        precondition(future.storageError!.contains("newer app version"))
        print("PASS: stable IDs, persistent bookmarks, reads and search opens, ranking and sorting, history reset, SQL bindings, failed-write rollback, corrupt/newer schemas, and isolated local stores")
    }

    private static func sql(_ command: String, at url: URL) throws {
        var database: OpaquePointer?
        guard sqlite3_open(url.path, &database) == SQLITE_OK else { fatalError("Could not open test database") }
        defer { sqlite3_close(database) }
        guard sqlite3_exec(database, command, nil, nil, nil) == SQLITE_OK else {
            fatalError(String(cString: sqlite3_errmsg(database)))
        }
    }
}
