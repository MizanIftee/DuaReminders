import Foundation
import Observation
import SQLite3

struct DuaActivity: Equatable {
    var isBookmarked = false
    var bookmarkedAt: Date?
    var readCount = 0
    var searchOpenCount = 0
    var lastReadAt: Date?

    var interestScore: Int { readCount + searchOpenCount * 2 }
}

enum DuaSortOrder: String, CaseIterable, Identifiable {
    case recommended = "For You"
    case mostRead = "Most Read"
    case recentlyRead = "Recently Read"
    case title = "Title"

    var id: String { rawValue }
}

@Observable
@MainActor
final class DuaActivityStore {
    static let shared = DuaActivityStore()

    private(set) var activities: [String: DuaActivity] = [:]
    private(set) var storageError: String?
    private(set) var isAvailable = false

    @ObservationIgnored private let databaseURL: URL
    @ObservationIgnored private var database: DuaActivityDatabase?

    init(databaseURL: URL? = nil) {
        self.databaseURL = databaseURL ?? URL.applicationSupportDirectory
            .appendingPathComponent(Bundle.main.bundleIdentifier ?? "com.mriftee.DuaReminders.mac", isDirectory: true)
            .appendingPathComponent("library.sqlite3")
        reload()
    }

    func activity(for dua: Dua) -> DuaActivity {
        activities[dua.id] ?? DuaActivity()
    }

    func toggleBookmark(_ dua: Dua, at date: Date = .now) {
        update { try $0.toggleBookmark(id: dua.id, at: date) }
    }

    func recordRead(_ dua: Dua, fromSearch: Bool = false, at date: Date = .now) {
        update { try $0.recordRead(id: dua.id, fromSearch: fromSearch, at: date) }
    }

    var hasReadingHistory: Bool {
        activities.values.contains { $0.readCount > 0 }
    }

    func clearReadingHistory() {
        update { try $0.clearReadingHistory() }
    }

    func reload() {
        do {
            let opened = try DuaActivityDatabase(url: databaseURL)
            let loaded = try opened.load()
            database = opened
            activities = loaded
            isAvailable = true
            storageError = nil
        } catch {
            database = nil
            isAvailable = false
            storageError = "Could not load your saved library. \(error.localizedDescription)"
        }
    }

    func bookmarks(in duas: [Dua]) -> [Dua] {
        duas.enumerated()
            .filter { activity(for: $0.element).isBookmarked }
            .sorted {
                let left = activity(for: $0.element).bookmarkedAt ?? .distantPast
                let right = activity(for: $1.element).bookmarkedAt ?? .distantPast
                return left == right ? $0.offset < $1.offset : left > right
            }
            .map(\.element)
    }

    func suggestions(in duas: [Dua], limit: Int = 3) -> [Dua] {
        let visited = duas.filter {
            let activity = activity(for: $0)
            return $0.isDailyUse && (activity.isBookmarked || activity.readCount > 0)
        }
        return Array(sorted(visited, by: .recommended).prefix(max(0, limit)))
    }

    func sorted(_ duas: [Dua], by order: DuaSortOrder) -> [Dua] {
        duas.enumerated().sorted { left, right in
            let a = activity(for: left.element)
            let b = activity(for: right.element)
            switch order {
            case .recommended:
                if a.isBookmarked != b.isBookmarked { return a.isBookmarked }
                if a.interestScore != b.interestScore { return a.interestScore > b.interestScore }
                if a.lastReadAt != b.lastReadAt { return (a.lastReadAt ?? .distantPast) > (b.lastReadAt ?? .distantPast) }
                if a.bookmarkedAt != b.bookmarkedAt { return (a.bookmarkedAt ?? .distantPast) > (b.bookmarkedAt ?? .distantPast) }
            case .mostRead:
                if a.readCount != b.readCount { return a.readCount > b.readCount }
                if a.lastReadAt != b.lastReadAt { return (a.lastReadAt ?? .distantPast) > (b.lastReadAt ?? .distantPast) }
            case .recentlyRead:
                if a.lastReadAt != b.lastReadAt { return (a.lastReadAt ?? .distantPast) > (b.lastReadAt ?? .distantPast) }
            case .title:
                let comparison = left.element.title.localizedStandardCompare(right.element.title)
                if comparison != .orderedSame { return comparison == .orderedAscending }
            }
            return left.offset < right.offset
        }.map(\.element)
    }

    private func update(_ mutation: (DuaActivityDatabase) throws -> Void) {
        guard let database else { return }
        do {
            // Publish only committed state so a failed disk write never looks like a saved bookmark.
            let saved = try database.transaction {
                try mutation(database)
                return try database.load()
            }
            activities = saved
            storageError = nil
        } catch {
            storageError = "Could not save your library changes. \(error.localizedDescription)"
        }
    }
}

private final class DuaActivityDatabase {
    private var connection: OpaquePointer?

    init(url: URL) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let result = sqlite3_open_v2(url.path, &connection, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil)
        guard result == SQLITE_OK else {
            let failure = error()
            sqlite3_close(connection)
            connection = nil
            throw failure
        }
        do {
            sqlite3_busy_timeout(connection, 2_000)
            let version = try statement("PRAGMA user_version") { query in
                guard sqlite3_step(query) == SQLITE_ROW else { throw error() }
                return sqlite3_column_int(query, 0)
            }
            guard version <= 1 else {
                throw DatabaseError(message: "This library was saved by a newer app version. Please update the app.")
            }
            try execute("""
                CREATE TABLE IF NOT EXISTS dua_activity (
                    dua_id TEXT PRIMARY KEY NOT NULL,
                    is_bookmarked INTEGER NOT NULL DEFAULT 0 CHECK (is_bookmarked IN (0, 1)),
                    bookmarked_at REAL,
                    read_count INTEGER NOT NULL DEFAULT 0 CHECK (read_count >= 0),
                    search_open_count INTEGER NOT NULL DEFAULT 0 CHECK (search_open_count BETWEEN 0 AND read_count),
                    last_read_at REAL
                )
                """)
            try execute("PRAGMA user_version = 1")
        } catch {
            sqlite3_close(connection)
            connection = nil
            throw error
        }
    }

    deinit {
        sqlite3_close(connection)
    }

    func load() throws -> [String: DuaActivity] {
        try statement("SELECT dua_id, is_bookmarked, bookmarked_at, read_count, search_open_count, last_read_at FROM dua_activity") { query in
            var result: [String: DuaActivity] = [:]
            while true {
                switch sqlite3_step(query) {
                case SQLITE_ROW:
                    let id = String(cString: sqlite3_column_text(query, 0))
                    result[id] = DuaActivity(
                        isBookmarked: sqlite3_column_int(query, 1) != 0,
                        bookmarkedAt: date(query, at: 2),
                        readCount: Int(sqlite3_column_int64(query, 3)),
                        searchOpenCount: Int(sqlite3_column_int64(query, 4)),
                        lastReadAt: date(query, at: 5)
                    )
                case SQLITE_DONE: return result
                default: throw error()
                }
            }
        }
    }

    func toggleBookmark(id: String, at date: Date) throws {
        try execute("""
            INSERT INTO dua_activity (dua_id, is_bookmarked, bookmarked_at) VALUES (?, 1, ?)
            ON CONFLICT (dua_id) DO UPDATE SET
                is_bookmarked = 1 - is_bookmarked,
                bookmarked_at = CASE WHEN is_bookmarked = 0 THEN excluded.bookmarked_at ELSE NULL END
            """, bindings: [.text(id), .number(date.timeIntervalSince1970)])
    }

    func recordRead(id: String, fromSearch: Bool, at date: Date) throws {
        try execute("""
            INSERT INTO dua_activity (dua_id, read_count, search_open_count, last_read_at) VALUES (?, 1, ?, ?)
            ON CONFLICT (dua_id) DO UPDATE SET
                read_count = read_count + 1,
                search_open_count = search_open_count + excluded.search_open_count,
                last_read_at = MAX(COALESCE(last_read_at, excluded.last_read_at), excluded.last_read_at)
            """, bindings: [.text(id), .number(fromSearch ? 1 : 0), .number(date.timeIntervalSince1970)])
    }

    func clearReadingHistory() throws {
        try execute("UPDATE dua_activity SET read_count = 0, search_open_count = 0, last_read_at = NULL")
        try execute("DELETE FROM dua_activity WHERE is_bookmarked = 0")
    }

    func transaction<T>(_ operation: () throws -> T) throws -> T {
        try execute("BEGIN IMMEDIATE")
        do {
            let value = try operation()
            try execute("COMMIT")
            return value
        } catch {
            try? execute("ROLLBACK")
            throw error
        }
    }

    private enum Binding {
        case text(String)
        case number(Double)
    }

    private func execute(_ sql: String, bindings: [Binding] = []) throws {
        try statement(sql, bindings: bindings) { query in
            guard sqlite3_step(query) == SQLITE_DONE else { throw error() }
        }
    }

    private func statement<T>(_ sql: String, bindings: [Binding] = [], operation: (OpaquePointer) throws -> T) throws -> T {
        var query: OpaquePointer?
        guard sqlite3_prepare_v2(connection, sql, -1, &query, nil) == SQLITE_OK, let query else {
            throw error()
        }
        defer { sqlite3_finalize(query) }
        for (offset, binding) in bindings.enumerated() {
            let index = Int32(offset + 1)
            let status: Int32
            switch binding {
            case let .text(text):
                status = sqlite3_bind_text(query, index, text, -1, unsafeBitCast(-1, to: sqlite3_destructor_type.self))
            case let .number(number):
                status = sqlite3_bind_double(query, index, number)
            }
            guard status == SQLITE_OK else { throw error() }
        }
        return try operation(query)
    }

    private func date(_ query: OpaquePointer, at index: Int32) -> Date? {
        sqlite3_column_type(query, index) == SQLITE_NULL ? nil : Date(timeIntervalSince1970: sqlite3_column_double(query, index))
    }

    private func error() -> DatabaseError {
        DatabaseError(message: connection.map { String(cString: sqlite3_errmsg($0)) } ?? "The local library database could not be opened.")
    }

    private struct DatabaseError: LocalizedError {
        let message: String
        var errorDescription: String? { message }
    }
}
