import Combine
import Foundation
import UserNotifications

enum ReminderSelection: Hashable, Codable, Sendable {
    case automatic
    case category(DuaCategory)
    case dua(String)

    func title(in duas: [Dua]) -> String {
        switch self {
        case .automatic: return "Automatic (selected themes)"
        case .category(.quranic): return "Quranic Duas and Recitations"
        case let .category(category):
            return category.title.hasSuffix("Duas") ? category.title : "\(category.title) Duas"
        case let .dua(id): return duas.first { $0.id == id }?.title ?? "Unavailable entry"
        }
    }
}

struct DuaReminder: Identifiable, Equatable, Codable, Sendable {
    var id = UUID().uuidString
    var isEnabled = true
    var hour: Int
    var minute: Int
    var selection: ReminderSelection = .automatic

    var time: Date {
        get { Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: .now) ?? .now }
        set {
            let parts = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            hour = parts.hour ?? 0
            minute = parts.minute ?? 0
        }
    }
}

struct ReminderPreferences: Equatable, Codable, Sendable {
    var selectedCategories: Set<DuaCategory> = Set(DuaCategory.allCases)
    var reminders: [DuaReminder]

    var enabledReminders: [DuaReminder] { reminders.filter(\.isEnabled) }

    static let defaults = ReminderPreferences(reminders: [
        DuaReminder(id: "morning", hour: 7, minute: 0, selection: .category(.morning)),
        DuaReminder(id: "evening", hour: 18, minute: 30, selection: .category(.evening))
    ])
}

enum ReminderStore {
    static let configurationKey = "reminderConfigurationV2"
    private static let legacyKeys = ["selectedCategories", "morningEnabled", "eveningEnabled", "nightEnabled", "morningTime", "eveningTime", "nightTime"]

    private struct Envelope: Codable {
        let version: Int
        let preferences: ReminderPreferences
    }

    static func hasSavedPreferences(in defaults: UserDefaults = .standard) -> Bool {
        defaults.object(forKey: configurationKey) != nil || legacyKeys.contains { defaults.object(forKey: $0) != nil }
    }

    static func load(from defaults: UserDefaults = .standard, calendar: Calendar = .current) throws -> ReminderPreferences {
        if defaults.object(forKey: configurationKey) != nil {
            guard let data = defaults.data(forKey: configurationKey) else { throw ReminderError.savedData }
            struct Header: Decodable { let version: Int }
            guard let header = try? JSONDecoder().decode(Header.self, from: data) else { throw ReminderError.savedData }
            guard header.version == 2 else { throw ReminderError.newerVersion }
            guard let envelope = try? JSONDecoder().decode(Envelope.self, from: data) else { throw ReminderError.savedData }
            try ReminderPlan.validateStructure(envelope.preferences)
            return envelope.preferences
        }
        guard hasSavedPreferences(in: defaults) else { return .defaults }

        let stored = defaults.stringArray(forKey: "selectedCategories")
        let categories = Set(stored?.compactMap(DuaCategory.init(rawValue:)) ?? DuaCategory.allCases)
        if let stored, stored.count != categories.count { throw ReminderError.savedData }
        let slots = [("morning", 7, 0, true), ("evening", 18, 30, true), ("night", 22, 0, false)]
        var seenTimes = Set<Int>()
        let reminders = try slots.map { name, hour, minute, enabled in
            var value = DuaReminder(id: "legacy-\(name)", isEnabled: defaults.object(forKey: "\(name)Enabled") as? Bool ?? enabled,
                                    hour: hour, minute: minute)
            if defaults.object(forKey: "\(name)Time") != nil {
                guard let interval = defaults.object(forKey: "\(name)Time") as? TimeInterval,
                      interval.isFinite, interval >= Date.distantPast.timeIntervalSince1970,
                      interval <= Date.distantFuture.timeIntervalSince1970 else { throw ReminderError.savedData }
                let parts = calendar.dateComponents([.hour, .minute], from: Date(timeIntervalSince1970: interval))
                value.hour = parts.hour ?? hour
                value.minute = parts.minute ?? minute
            }
            if value.isEnabled, !seenTimes.insert(value.hour * 60 + value.minute).inserted {
                value.isEnabled = false
            }
            return value
        }
        // An empty legacy selection meant all themes in earlier versions.
        return ReminderPreferences(selectedCategories: categories.isEmpty ? Set(DuaCategory.allCases) : categories, reminders: reminders)
    }

    static func save(_ preferences: ReminderPreferences, to defaults: UserDefaults = .standard) throws {
        try ReminderPlan.validateStructure(preferences)
        let data = try JSONEncoder().encode(Envelope(version: 2, preferences: preferences))
        defaults.set(data, forKey: configurationKey)
    }
}

enum ReminderPeriod: String {
    case morning = "Morning", afternoon = "Afternoon", evening = "Evening", night = "Night"

    static func at(hour: Int) -> ReminderPeriod {
        switch hour {
        case 5..<12: return .morning
        case 12..<17: return .afternoon
        case 17..<21: return .evening
        default: return .night
        }
    }

    var notificationTitle: String { "Recite \(rawValue) Duas" }
}

enum ReminderError: LocalizedError {
    case savedData, newerVersion, invalidTime, duplicateID, duplicateReminder, noAutomaticThemes, noMatchingDuas(String)
    case notAccepted, restoreFailed

    var errorDescription: String? {
        switch self {
        case .savedData: return "Saved reminders could not be read. They have not been replaced."
        case .newerVersion: return "These reminders were saved by a newer app version. Please update the app."
        case .invalidTime: return "A reminder has an invalid time. Choose a valid hour and minute."
        case .duplicateID: return "The reminder list contains duplicate identifiers. No changes were saved."
        case .duplicateReminder: return "Two enabled reminders have the same time and selection. Remove one or change its selection."
        case .noAutomaticThemes: return "Select at least one theme for Automatic reminders."
        case let .noMatchingDuas(title): return "No daily-use entries are available for \(title). Choose another collection or dua."
        case .notAccepted: return "The system did not keep the complete notification schedule, possibly because of its notification limit. Your previous schedule was restored. Disable some reminders and try again."
        case .restoreFailed: return "The system could not keep the new schedule or fully restore the previous one. Your saved settings are intact. Reduce enabled reminders and save again."
        }
    }
}

enum ReminderPlan {
    static let identifierPrefix = "dua-reminder-"
    static let testIdentifier = "dua-test-preview"

    private struct TimeAndSelection: Hashable {
        let hour: Int
        let minute: Int
        let selection: ReminderSelection
    }

    static func validateStructure(_ preferences: ReminderPreferences) throws {
        guard Set(preferences.reminders.map(\.id)).count == preferences.reminders.count,
              preferences.reminders.allSatisfy({ !$0.id.isEmpty }) else { throw ReminderError.duplicateID }
        guard preferences.reminders.allSatisfy({ (0...23).contains($0.hour) && (0...59).contains($0.minute) }) else {
            throw ReminderError.invalidTime
        }
    }

    static func pool(for reminder: DuaReminder, preferences: ReminderPreferences, duas: [Dua]) -> [Dua] {
        let daily = duas.filter(\.isDailyUse)
        switch reminder.selection {
        case let .dua(id): return daily.filter { $0.id == id }
        case let .category(category): return DuaCollection.entries(for: category, in: daily)
        case .automatic:
            let selected = daily.filter { !preferences.selectedCategories.isDisjoint(with: $0.categories) }
            let timed: Set<DuaCategory> = [.morning, .evening, .beforeSleep, .afterSleep]
            let appropriate: Set<DuaCategory>
            switch ReminderPeriod.at(hour: reminder.hour) {
            case .morning: appropriate = [.morning, .afterSleep]
            case .afternoon: appropriate = []
            case .evening: appropriate = [.evening]
            case .night: appropriate = [.beforeSleep, .afterSleep]
            }
            return selected.filter {
                let contexts = Set($0.categories).intersection(timed)
                return contexts.isEmpty || !contexts.isDisjoint(with: appropriate)
            }
        }
    }

    static func title(for reminder: DuaReminder, duas: [Dua]) -> String {
        switch reminder.selection {
        case .automatic: return ReminderPeriod.at(hour: reminder.hour).notificationTitle
        case let .dua(id):
            guard let dua = duas.first(where: { $0.id == id && $0.isDailyUse }) else { return "Unavailable for daily reminders" }
            return "Recite \(dua.title)"
        case let .category(category):
            switch category {
            case .beforeSleep: return "Recite Duas Before Sleep"
            case .afterSleep: return "Recite Duas After Waking"
            default: return "Recite \(reminder.selection.title(in: duas))"
            }
        }
    }

    static func content(for reminder: DuaReminder, preferences: ReminderPreferences, duas: [Dua]) throws -> UNMutableNotificationContent {
        guard (0...23).contains(reminder.hour), (0...59).contains(reminder.minute) else { throw ReminderError.invalidTime }
        if case .automatic = reminder.selection, preferences.selectedCategories.isEmpty { throw ReminderError.noAutomaticThemes }
        let entries = pool(for: reminder, preferences: preferences, duas: duas)
        guard !entries.isEmpty else { throw ReminderError.noMatchingDuas(reminder.selection.title(in: duas)) }
        let content = UNMutableNotificationContent()
        content.title = title(for: reminder, duas: duas)
        content.sound = .default
        switch reminder.selection {
        case let .dua(id):
            let dua = entries[0]
            content.subtitle = dua.source
            content.body = "\(dua.arabic)\n\(dua.banglaTranslation)\n\(dua.translation)"
            content.userInfo = ["duaID": id]
        case let .category(category):
            content.subtitle = "\(entries.count) duas and recitations"
            content.body = entries.prefix(5).map(\.title).joined(separator: "\n")
            content.userInfo = ["duaCategory": category.rawValue]
        case .automatic:
            content.subtitle = "\(entries.count) entries from your selected themes"
            content.body = entries.prefix(5).map(\.title).joined(separator: "\n")
            content.userInfo = ["openLibrary": true]
        }
        return content
    }

    static func requests(using preferences: ReminderPreferences, duas: [Dua]) throws -> [UNNotificationRequest] {
        try validateStructure(preferences)
        var seen = Set<TimeAndSelection>()
        return try preferences.enabledReminders.map { reminder in
            guard seen.insert(TimeAndSelection(hour: reminder.hour, minute: reminder.minute, selection: reminder.selection)).inserted else { throw ReminderError.duplicateReminder }
            return UNNotificationRequest(
                identifier: identifierPrefix + "daily-" + reminder.id,
                content: try content(for: reminder, preferences: preferences, duas: duas),
                trigger: UNCalendarNotificationTrigger(dateMatching: DateComponents(hour: reminder.hour, minute: reminder.minute), repeats: true)
            )
        }
    }

    static func destination(from userInfo: [AnyHashable: Any]) -> ReminderDestination? {
        if let id = userInfo["duaID"] as? String { return .dua(id) }
        if let raw = userInfo["duaCategory"] as? String, let category = DuaCategory(rawValue: raw) { return .category(category) }
        if userInfo["openLibrary"] as? Bool == true { return .library }
        return nil
    }
}

enum ReminderDestination: Equatable, Sendable {
    case library
    case category(DuaCategory)
    case dua(String)
}

@MainActor
final class ReminderNavigation: ObservableObject {
    static let shared = ReminderNavigation()
    @Published var destination: ReminderDestination?
}

@MainActor
protocol ReminderNotificationClient {
    func pending() async -> [UNNotificationRequest]
    func add(_ request: UNNotificationRequest) async throws
    func remove(_ identifiers: [String])
    func authorizationStatus() async -> UNAuthorizationStatus
    func requestPermission() async throws -> Bool
}

@MainActor
private struct SystemReminderNotificationClient: ReminderNotificationClient {
    let center: UNUserNotificationCenter
    func pending() async -> [UNNotificationRequest] { await center.pendingNotificationRequests() }
    func add(_ request: UNNotificationRequest) async throws { try await center.add(request) }
    func remove(_ identifiers: [String]) { center.removePendingNotificationRequests(withIdentifiers: identifiers) }
    func authorizationStatus() async -> UNAuthorizationStatus { await center.notificationSettings().authorizationStatus }
    func requestPermission() async throws -> Bool { try await center.requestAuthorization(options: [.alert, .sound]) }
}

@MainActor
final class ReminderScheduler: NSObject, UNUserNotificationCenterDelegate {
    static let shared: ReminderScheduler = {
        let center = UNUserNotificationCenter.current()
        let scheduler = ReminderScheduler(client: SystemReminderNotificationClient(center: center))
        center.delegate = scheduler
        return scheduler
    }()

    private let client: any ReminderNotificationClient
    private var scheduleUpdate: Task<Int, Error>?
    private var restoreTask: Task<Void, Never>?
    private(set) var lastScheduleError: String?

    init(client: any ReminderNotificationClient) {
        self.client = client
        super.init()
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        guard response.actionIdentifier == UNNotificationDefaultActionIdentifier,
              let destination = ReminderPlan.destination(from: response.notification.request.content.userInfo) else { return }
        await MainActor.run { ReminderNavigation.shared.destination = destination }
    }

    func authorizationStatus() async -> UNAuthorizationStatus { await client.authorizationStatus() }

    func requestPermissionIfNeeded() async throws -> Bool {
        switch await client.authorizationStatus() {
        case .authorized, .provisional, .ephemeral: return true
        case .denied: return false
        case .notDetermined: return try await client.requestPermission()
        @unknown default: return false
        }
    }

    func schedule(using preferences: ReminderPreferences, duas: [Dua]) async throws -> Int {
        let previousUpdate = scheduleUpdate
        let update = Task {
            _ = try? await previousUpdate?.value
            do {
                let requests = try ReminderPlan.requests(using: preferences, duas: duas)
                let existing = await client.pending()
                let owned = existing.filter { $0.identifier.hasPrefix(ReminderPlan.identifierPrefix) }
                let preserved = existing.filter { !$0.identifier.hasPrefix(ReminderPlan.identifierPrefix) }
                client.remove(owned.map(\.identifier))
                do {
                    for request in requests { try await client.add(request) }
                    let kept = Set(await client.pending().map(\.identifier))
                    guard Set((requests + preserved).map(\.identifier)).isSubset(of: kept) else { throw ReminderError.notAccepted }
                    lastScheduleError = nil
                    return requests.count
                } catch {
                    client.remove(requests.map(\.identifier))
                    for request in existing { try? await client.add(request) }
                    let restored = Set(await client.pending().map(\.identifier))
                    guard Set(existing.map(\.identifier)).isSubset(of: restored) else { throw ReminderError.restoreFailed }
                    throw error
                }
            } catch {
                lastScheduleError = error.localizedDescription
                throw error
            }
        }
        scheduleUpdate = update
        return try await update.value
    }

    func restoreSavedScheduleIfNeeded(duas: [Dua]) async {
        if let restoreTask { await restoreTask.value; return }
        let task = Task {
            guard ReminderStore.hasSavedPreferences() else { return }
            do {
                let preferences = try ReminderStore.load()
                switch await authorizationStatus() {
                case .authorized, .provisional, .ephemeral: break
                default: return
                }
                _ = try await schedule(using: preferences, duas: duas)
                try ReminderStore.save(preferences)
            } catch {
                lastScheduleError = error.localizedDescription
            }
        }
        restoreTask = task
        await task.value
    }

    func pendingReminderCount() async -> Int {
        await client.pending().filter { $0.identifier.hasPrefix(ReminderPlan.identifierPrefix) }.count
    }

    func sendTest(for reminder: DuaReminder, preferences: ReminderPreferences, duas: [Dua]) async throws {
        let content = try ReminderPlan.content(for: reminder, preferences: preferences, duas: duas)
        let existing = await client.pending()
        let request = UNNotificationRequest(identifier: ReminderPlan.testIdentifier, content: content,
                                            trigger: UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false))
        try await client.add(request)
        let kept = Set(await client.pending().map(\.identifier))
        if !Set(existing.map(\.identifier)).isSubset(of: kept) || !kept.contains(request.identifier) {
            client.remove([request.identifier])
            for old in existing where !kept.contains(old.identifier) { try? await client.add(old) }
            let restored = Set(await client.pending().map(\.identifier))
            guard Set(existing.map(\.identifier)).isSubset(of: restored) else { throw ReminderError.restoreFailed }
            throw ReminderError.notAccepted
        }
    }
}
