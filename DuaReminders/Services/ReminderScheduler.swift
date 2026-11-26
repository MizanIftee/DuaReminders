import Foundation
import UserNotifications

struct ReminderPreferences {
    var selectedCategories: Set<DuaCategory>
    var morningEnabled: Bool
    var eveningEnabled: Bool
    var nightEnabled: Bool
    var morningTime: Date
    var eveningTime: Date
    var nightTime: Date

    func enabledSlots(calendar: Calendar = .current) -> [ReminderSlot] {
        let candidates = [
            ("morning", morningEnabled, morningTime),
            ("evening", eveningEnabled, eveningTime),
            ("night", nightEnabled, nightTime)
        ]
        var seenTimes = Set<Int>()
        return candidates.compactMap { id, enabled, time in
            let parts = calendar.dateComponents([.hour, .minute], from: time)
            let minuteOfDay = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
            guard enabled, seenTimes.insert(minuteOfDay).inserted else { return nil }
            return ReminderSlot(id: id, time: time)
        }
    }

    static let defaults = ReminderPreferences(
        selectedCategories: Set(DuaCategory.allCases),
        morningEnabled: true,
        eveningEnabled: true,
        nightEnabled: false,
        morningTime: Date.hourMinute(hour: 7, minute: 0),
        eveningTime: Date.hourMinute(hour: 18, minute: 30),
        nightTime: Date.hourMinute(hour: 22, minute: 0)
    )
}

enum ReminderStore {
    private static let categoryKey = "selectedCategories"
    private static let morningEnabledKey = "morningEnabled"
    private static let eveningEnabledKey = "eveningEnabled"
    private static let nightEnabledKey = "nightEnabled"
    private static let morningTimeKey = "morningTime"
    private static let eveningTimeKey = "eveningTime"
    private static let nightTimeKey = "nightTime"

    static var hasSavedPreferences: Bool {
        UserDefaults.standard.object(forKey: categoryKey) != nil
    }

    static func load() -> ReminderPreferences {
        let defaults = UserDefaults.standard
        let selected = defaults.stringArray(forKey: categoryKey)?
            .compactMap(DuaCategory.init(rawValue:)) ?? Array(DuaCategory.allCases)

        return ReminderPreferences(
            selectedCategories: Set(selected),
            morningEnabled: defaults.object(forKey: morningEnabledKey) as? Bool ?? ReminderPreferences.defaults.morningEnabled,
            eveningEnabled: defaults.object(forKey: eveningEnabledKey) as? Bool ?? ReminderPreferences.defaults.eveningEnabled,
            nightEnabled: defaults.object(forKey: nightEnabledKey) as? Bool ?? ReminderPreferences.defaults.nightEnabled,
            morningTime: Date(timeIntervalSince1970: defaults.object(forKey: morningTimeKey) as? TimeInterval ?? ReminderPreferences.defaults.morningTime.timeIntervalSince1970),
            eveningTime: Date(timeIntervalSince1970: defaults.object(forKey: eveningTimeKey) as? TimeInterval ?? ReminderPreferences.defaults.eveningTime.timeIntervalSince1970),
            nightTime: Date(timeIntervalSince1970: defaults.object(forKey: nightTimeKey) as? TimeInterval ?? ReminderPreferences.defaults.nightTime.timeIntervalSince1970)
        )
    }

    static func save(_ preferences: ReminderPreferences) {
        let defaults = UserDefaults.standard
        defaults.set(preferences.selectedCategories.map(\.rawValue), forKey: categoryKey)
        defaults.set(preferences.morningEnabled, forKey: morningEnabledKey)
        defaults.set(preferences.eveningEnabled, forKey: eveningEnabledKey)
        defaults.set(preferences.nightEnabled, forKey: nightEnabledKey)
        defaults.set(preferences.morningTime.timeIntervalSince1970, forKey: morningTimeKey)
        defaults.set(preferences.eveningTime.timeIntervalSince1970, forKey: eveningTimeKey)
        defaults.set(preferences.nightTime.timeIntervalSince1970, forKey: nightTimeKey)
    }
}

struct ReminderSlot {
    let id: String
    let time: Date
}

enum ReminderPeriod: String {
    case morning = "Morning"
    case afternoon = "Afternoon"
    case evening = "Evening"
    case night = "Night"

    static func at(_ time: Date, calendar: Calendar = .current) -> ReminderPeriod {
        switch calendar.component(.hour, from: time) {
        case 5..<12: return .morning
        case 12..<17: return .afternoon
        case 17..<21: return .evening
        default: return .night
        }
    }

    var notificationTitle: String { "Recite \(rawValue) Duas" }
}

enum ReminderPlan {
    static let identifierPrefix = "dua-reminder-"

    static func obsoleteIdentifiers(in existing: [String], keeping identifiers: Set<String>) -> [String] {
        existing.filter { $0.hasPrefix(identifierPrefix) && !identifiers.contains($0) }
    }

    static func content(at time: Date, dua: Dua, calendar: Calendar = .current) -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = ReminderPeriod.at(time, calendar: calendar).notificationTitle
        content.subtitle = dua.title
        content.body = "\(dua.banglaTranslation)\n\(dua.translation)\n\(dua.source)"
        content.sound = .default
        return content
    }

    static func requests(using preferences: ReminderPreferences, duas: [Dua], calendar: Calendar = .current) -> [UNNotificationRequest] {
        let matching = duas.filter { !preferences.selectedCategories.isDisjoint(with: $0.categories) }
        let pool = matching.isEmpty ? duas : matching
        let slots = preferences.enabledSlots(calendar: calendar)
        guard !pool.isEmpty, !slots.isEmpty else { return [] }

        // Seven repeating weekday requests per time keep daily reminders active with varied content.
        return (1...7).flatMap { weekday in
            slots.enumerated().map { slotIndex, slot in
                let dua = pool[((weekday - 1) * slots.count + slotIndex) % pool.count]
                let time = calendar.dateComponents([.hour, .minute], from: slot.time)
                let components = DateComponents(hour: time.hour, minute: time.minute, weekday: weekday)
                let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
                return UNNotificationRequest(
                    identifier: "\(identifierPrefix)weekly-\(weekday)-\(slot.id)",
                    content: content(at: slot.time, dua: dua, calendar: calendar),
                    trigger: trigger
                )
            }
        }
    }
}

@MainActor
final class ReminderScheduler: NSObject, UNUserNotificationCenterDelegate {
    static let shared = ReminderScheduler()

    private let notificationCenter: UNUserNotificationCenter
    private var scheduleUpdate: Task<Int, Error>?
    private var restoreTask: Task<Void, Never>?
    private(set) var lastScheduleError: String?

    private override init() {
        notificationCenter = .current()
        super.init()
        notificationCenter.delegate = self
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }

    func authorizationStatus() async -> UNAuthorizationStatus {
        let settings = await notificationCenter.notificationSettings()
        return settings.authorizationStatus
    }

    func requestPermissionIfNeeded() async throws -> Bool {
        let status = await authorizationStatus()

        switch status {
        case .authorized, .provisional, .ephemeral:
            return true
        case .denied:
            return false
        case .notDetermined:
            return try await notificationCenter.requestAuthorization(options: [.alert, .sound, .badge])
        @unknown default:
            return false
        }
    }

    func schedule(using preferences: ReminderPreferences, duas: [Dua]) async throws -> Int {
        let requests = ReminderPlan.requests(using: preferences, duas: duas.shuffled())
        let previousUpdate = scheduleUpdate
        let update = Task {
            // Serialize launch migration and user saves so an older update cannot replace a new one.
            _ = try? await previousUpdate?.value
            let existing = await notificationCenter.pendingNotificationRequests()
            let identifiers = Set(requests.map(\.identifier))
            // Remove the old 63-request plan first to leave room for the replacement schedule.
            notificationCenter.removePendingNotificationRequests(withIdentifiers:
                ReminderPlan.obsoleteIdentifiers(in: existing.map(\.identifier), keeping: identifiers)
            )
            do {
                for request in requests {
                    try await notificationCenter.add(request)
                }
                lastScheduleError = nil
                return requests.count
            } catch {
                notificationCenter.removePendingNotificationRequests(withIdentifiers: Array(identifiers))
                for request in existing where request.identifier.hasPrefix(ReminderPlan.identifierPrefix) {
                    try? await notificationCenter.add(request)
                }
                lastScheduleError = error.localizedDescription
                throw error
            }
        }
        scheduleUpdate = update
        return try await update.value
    }

    func restoreSavedScheduleIfNeeded(duas: [Dua]) async {
        if let restoreTask {
            await restoreTask.value
            return
        }
        let task = Task {
            guard ReminderStore.hasSavedPreferences else { return }
            let status = await authorizationStatus()
            switch status {
            case .authorized, .provisional, .ephemeral: break
            default: return
            }
            do {
                _ = try await schedule(using: ReminderStore.load(), duas: duas)
            } catch {
                lastScheduleError = error.localizedDescription
            }
        }
        restoreTask = task
        await task.value
    }

    func pendingReminderCount() async -> Int {
        await notificationCenter.pendingNotificationRequests()
            .filter { $0.identifier.hasPrefix(ReminderPlan.identifierPrefix) }.count
    }

    func sendTest(at time: Date, dua: Dua) async throws {
        let request = UNNotificationRequest(
            identifier: "dua-test-preview",
            content: ReminderPlan.content(at: time, dua: dua),
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
        )
        try await notificationCenter.add(request)
    }
}

private extension Date {
    static func hourMinute(hour: Int, minute: Int) -> Date {
        Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: .now) ?? .now
    }
}
