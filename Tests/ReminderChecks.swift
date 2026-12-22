import Foundation
import UserNotifications

@main
enum ReminderChecks {
    @MainActor
    static func main() async throws {
        let duas = DuaLibrary.all
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Dhaka")!
        func time(_ hour: Int, _ minute: Int = 0) -> Date {
            calendar.date(from: DateComponents(year: 2026, month: 12, day: 20, hour: hour, minute: minute))!
        }
        for (hour, expected) in [(0, "Night"), (4, "Night"), (5, "Morning"), (11, "Morning"),
                                 (12, "Afternoon"), (16, "Afternoon"), (17, "Evening"),
                                 (20, "Evening"), (21, "Night")] {
            precondition(ReminderPeriod.at(hour: hour).notificationTitle == "Recite \(expected) Duas")
        }

        let evening = DuaReminder(id: "evening-test", hour: 19, minute: 0, selection: .category(.evening))
        var preferences = ReminderPreferences(selectedCategories: [.sadaqah], reminders: [evening])
        let requests = try ReminderPlan.requests(using: preferences, duas: duas)
        precondition(requests.count == 1, "One daily request per reminder, not seven per week")
        let request = requests[0]
        precondition(request.content.title == "Recite Evening Duas")
        precondition(ReminderPlan.destination(from: request.content.userInfo) == .category(.evening))
        let trigger = request.trigger as! UNCalendarNotificationTrigger
        precondition(trigger.repeats && trigger.dateComponents.hour == 19 && trigger.dateComponents.minute == 0)
        precondition(trigger.dateComponents.weekday == nil && trigger.dateComponents.day == nil && trigger.dateComponents.year == nil)
        let later = calendar.date(byAdding: .day, value: 100, to: time(19))!
        precondition(calendar.nextDate(after: later, matching: trigger.dateComponents, matchingPolicy: .nextTime)! > later)
        let explicitPool = ReminderPlan.pool(for: evening, preferences: preferences, duas: duas)
        precondition(explicitPool.allSatisfy { $0.categories.contains(.evening) })
        precondition(explicitPool.contains { $0.id == "surah-al-ikhlas" }, "Evening collection must include Al-Ikhlas")
        precondition(Array(explicitPool.prefix(3).map(\.id)) == ["surah-al-ikhlas", "surah-al-falaq", "surah-an-nas"])
        precondition(explicitPool.contains { $0.id == "praise-by-the-number-of-creation" })
        let bedtime = DuaReminder(hour: 23, minute: 0, selection: .category(.beforeSleep))
        let bedtimePool = ReminderPlan.pool(for: bedtime, preferences: preferences, duas: duas)
        precondition(Set(["ayatul-kursi", "al-baqarah-last-three-verses"]).isSubset(of: Set(bedtimePool.map(\.id))))
        let fear = DuaReminder(hour: 15, minute: 0, selection: .category(.fearDistress))
        let fearPreferences = ReminderPreferences(selectedCategories: [], reminders: [fear])
        let fearContent = try ReminderPlan.content(for: fear, preferences: fearPreferences, duas: duas)
        precondition(fearContent.title == "Recite Fear & Distress Duas" && fearContent.subtitle == "7 duas and recitations")
        precondition(ReminderPlan.destination(from: fearContent.userInfo) == .category(.fearDistress))
        let fearData = try JSONEncoder().encode(fearPreferences)
        let decodedFear = try JSONDecoder().decode(ReminderPreferences.self, from: fearData)
        precondition(decodedFear == fearPreferences)
        for id in ["praise-by-the-number-of-creation", "ayatul-kursi", "al-baqarah-last-three-verses",
                   "protection-from-peoples-harm", "remembrance-in-severe-distress", "preserve-blessings-and-wellbeing"] {
            let individual = DuaReminder(hour: 21, minute: 30, selection: .dua(id))
            let content = try ReminderPlan.content(for: individual, preferences: preferences, duas: duas)
            let dua = duas.first { $0.id == id }!
            precondition(content.body.contains(dua.arabic) && content.body.contains(dua.banglaTranslation))
            precondition(ReminderPlan.destination(from: content.userInfo) == .dua(id))
        }
        var earlyEvening = evening
        earlyEvening.hour = 14
        precondition(tryContent(earlyEvening, preferences, duas).title == "Recite Evening Duas", "Explicit selection must not be replaced by a time guess")

        let specific = DuaReminder(id: "specific", hour: 19, minute: 0, selection: .dua("surah-al-ikhlas"))
        preferences.reminders.append(specific)
        let sameTime = try ReminderPlan.requests(using: preferences, duas: duas)
        precondition(sameTime.count == 2 && Set(sameTime.map(\.identifier)).count == 2, "Different selections at the same time are allowed")
        precondition(sameTime[1].content.body.contains("قُلْ") && sameTime[1].content.body.contains("বলো"))
        precondition(ReminderPlan.destination(from: sameTime[1].content.userInfo) == .dua("surah-al-ikhlas"))
        var duplicate = specific
        duplicate.id = "duplicate"
        preferences.reminders.append(duplicate)
        expectFailure { _ = try ReminderPlan.requests(using: preferences, duas: duas) }
        preferences.reminders.removeLast()

        var automatic = DuaReminder(id: "automatic", hour: 7, minute: 0)
        preferences.selectedCategories = Set(DuaCategory.allCases)
        let morningPool = ReminderPlan.pool(for: automatic, preferences: preferences, duas: duas)
        precondition(morningPool.contains { $0.id == "surah-al-ikhlas" })
        precondition(!morningPool.contains { $0.id == "before-sleep-in-your-name" || $0.id == "evening-sovereignty-and-protection" })
        precondition(!morningPool.contains { $0.id == "ayatul-kursi" || $0.id == "al-baqarah-last-three-verses" })
        automatic.hour = 19
        let automaticEvening = ReminderPlan.pool(for: automatic, preferences: preferences, duas: duas)
        precondition(!automaticEvening.contains { $0.id == "morning-by-your-leave" })
        precondition(!automaticEvening.contains { !$0.isDailyUse })
        preferences.selectedCategories = [.morning]
        let onlyMorning = duas.filter { $0.id == "morning-by-your-leave" }
        expectFailure { _ = try ReminderPlan.content(for: automatic, preferences: preferences, duas: onlyMorning) }
        preferences.selectedCategories = []
        expectFailure { _ = try ReminderPlan.content(for: automatic, preferences: preferences, duas: duas) }
        // Global themes apply only to Automatic, not explicit choices.
        _ = try ReminderPlan.content(for: specific, preferences: preferences, duas: duas)
        let invalid = DuaReminder(hour: 12, minute: 0, selection: .dua("missing-id"))
        expectFailure { _ = try ReminderPlan.content(for: invalid, preferences: preferences, duas: duas) }
        let historical = DuaReminder(hour: 12, minute: 0, selection: .dua("bless-the-family-of-abu-awfa"))
        expectFailure { _ = try ReminderPlan.content(for: historical, preferences: preferences, duas: duas) }
        precondition(ReminderPlan.title(for: historical, duas: duas) == "Unavailable for daily reminders")
        precondition(ReminderPlan.destination(from: ["duaCategory": "unknown"]) == nil)

        let many = (0..<500).map { index in
            DuaReminder(id: "many-\(index)", hour: index / 60, minute: index % 60, selection: .category(.evening))
        }
        let unlimited = ReminderPreferences(reminders: many)
        precondition(tryRequests(unlimited, duas).count == 500, "No app-imposed three-reminder or arbitrary count cap")
        var paused = unlimited
        for index in paused.reminders.indices { paused.reminders[index].isEnabled = false }
        precondition(tryRequests(paused, duas).isEmpty)
        precondition(tryRequests(ReminderPreferences(reminders: []), duas).isEmpty)
        expectFailure { _ = try ReminderPlan.requests(using: ReminderPreferences(reminders: [DuaReminder(hour: 24, minute: 0)]), duas: duas) }
        expectFailure { _ = try ReminderPlan.requests(using: ReminderPreferences(reminders: [evening, evening]), duas: duas) }

        let suiteName = "com.mriftee.DuaReminders.ReminderChecks.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }
        precondition(!ReminderStore.hasSavedPreferences(in: defaults))
        precondition(tryLoad(defaults, calendar) == .defaults)
        defaults.set([DuaCategory.wellbeing.rawValue, DuaCategory.heartPurity.rawValue], forKey: "selectedCategories")
        defaults.set(true, forKey: "morningEnabled")
        defaults.set(true, forKey: "eveningEnabled")
        defaults.set(false, forKey: "nightEnabled")
        defaults.set(time(7, 15).timeIntervalSince1970, forKey: "morningTime")
        defaults.set(time(19).timeIntervalSince1970, forKey: "eveningTime")
        defaults.set(time(22, 45).timeIntervalSince1970, forKey: "nightTime")
        let migrated = try ReminderStore.load(from: defaults, calendar: calendar)
        precondition(migrated.reminders.count == 3 && migrated.enabledReminders.count == 2)
        precondition(migrated.reminders[0].hour == 7 && migrated.reminders[0].minute == 15)
        precondition(migrated.reminders[1].hour == 19 && migrated.reminders[2].minute == 45)
        precondition(migrated.reminders[0].selection == .automatic)
        precondition(migrated.selectedCategories == [.wellbeing, .heartPurity])
        let oldTime = defaults.double(forKey: "morningTime")
        try ReminderStore.save(unlimited, to: defaults)
        precondition(tryLoad(defaults, calendar) == unlimited)
        precondition(defaults.double(forKey: "morningTime") == oldTime, "Migration must not overwrite legacy preferences")
        try ReminderStore.save(ReminderPreferences(reminders: []), to: defaults)
        precondition(tryLoad(defaults, calendar).reminders.isEmpty, "Deleting all must not recreate old reminders")
        defaults.set(Data("broken".utf8), forKey: ReminderStore.configurationKey)
        expectFailure { _ = try ReminderStore.load(from: defaults) }
        precondition(defaults.data(forKey: ReminderStore.configurationKey) == Data("broken".utf8))
        defaults.set(Data("{\"version\":99}".utf8), forKey: ReminderStore.configurationKey)
        expectFailure { _ = try ReminderStore.load(from: defaults) }
        defaults.removeObject(forKey: ReminderStore.configurationKey)
        defaults.set(time(7, 15).timeIntervalSince1970, forKey: "eveningTime")
        let coalesced = try ReminderStore.load(from: defaults, calendar: calendar)
        precondition(coalesced.enabledReminders.count == 1 && !coalesced.reminders[1].isEnabled, "Legacy duplicate times retain the former single-notification behavior")
        defaults.set("invalid-time", forKey: "morningTime")
        expectFailure { _ = try ReminderStore.load(from: defaults, calendar: calendar) }

        let client = FakeNotifications()
        let scheduler = ReminderScheduler(client: client)
        let other = UNNotificationRequest(identifier: "other-notification", content: UNMutableNotificationContent(),
                                          trigger: UNTimeIntervalNotificationTrigger(timeInterval: 3600, repeats: false))
        client.requests = [other, UNNotificationRequest(identifier: "dua-reminder-weekly-1-morning", content: UNMutableNotificationContent(), trigger: nil)]
        let savedCount = try await scheduler.schedule(using: ReminderPreferences(reminders: [evening, specific]), duas: duas)
        precondition(savedCount == 2 && client.requests.count == 3 && client.requests.contains { $0.identifier == other.identifier })
        precondition(!client.requests.contains { $0.identifier.contains("weekly") })
        let savedIDs = Set(client.requests.map(\.identifier))
        client.failNextAdd = true
        do { _ = try await scheduler.schedule(using: unlimited, duas: duas); preconditionFailure("Expected write failure") } catch {}
        precondition(Set(client.requests.map(\.identifier)) == savedIDs, "An add failure must restore the old schedule")
        client.capacity = 10
        do { _ = try await scheduler.schedule(using: unlimited, duas: duas); preconditionFailure("Expected eviction detection") } catch {}
        precondition(Set(client.requests.map(\.identifier)) == savedIDs, "Silent OS eviction, including unrelated requests, must be detected and rolled back")
        client.capacity = nil
        _ = try await scheduler.schedule(using: unlimited, duas: duas)
        precondition(client.requests.count == 501 && scheduler.lastScheduleError == nil)
        _ = try await scheduler.schedule(using: ReminderPreferences(reminders: []), duas: duas)
        precondition(client.requests.map(\.identifier) == [other.identifier])
        _ = try await scheduler.schedule(using: ReminderPreferences(reminders: [evening]), duas: duas)
        try await scheduler.sendTest(for: evening, preferences: preferences, duas: duas)
        let test = client.requests.first { $0.identifier == ReminderPlan.testIdentifier }!
        precondition((test.trigger as! UNTimeIntervalNotificationTrigger).timeInterval == 5)
        precondition(test.content.title == "Recite Evening Duas")
        precondition(client.requests.contains { $0.identifier == ReminderPlan.identifierPrefix + "daily-" + evening.id })
        client.remove([ReminderPlan.testIdentifier])
        let beforeTest = Set(client.requests.map(\.identifier))
        client.capacity = client.requests.count
        do { try await scheduler.sendTest(for: evening, preferences: preferences, duas: duas); preconditionFailure("Expected test eviction protection") } catch {}
        precondition(Set(client.requests.map(\.identifier)) == beforeTest, "A test must not silently evict a saved reminder or unrelated notification")
        print("PASS: 500 reminders without an app cap, explicit 19:00 Evening selection, individual duas, daily recurrence, migration and corrupt-data protection, duplicate rules, historical exclusions, notification routes, failure/eviction rollback, and test notifications")
    }

    static func expectFailure(_ operation: () throws -> Void) {
        do { try operation(); preconditionFailure("Expected failure") } catch {}
    }
    static func tryContent(_ reminder: DuaReminder, _ preferences: ReminderPreferences, _ duas: [Dua]) -> UNMutableNotificationContent {
        try! ReminderPlan.content(for: reminder, preferences: preferences, duas: duas)
    }
    static func tryRequests(_ preferences: ReminderPreferences, _ duas: [Dua]) -> [UNNotificationRequest] {
        try! ReminderPlan.requests(using: preferences, duas: duas)
    }
    static func tryLoad(_ defaults: UserDefaults, _ calendar: Calendar) -> ReminderPreferences {
        try! ReminderStore.load(from: defaults, calendar: calendar)
    }
}

@MainActor
private final class FakeNotifications: ReminderNotificationClient {
    var requests: [UNNotificationRequest] = []
    var capacity: Int?
    var failNextAdd = false

    func pending() async -> [UNNotificationRequest] { requests }
    func add(_ request: UNNotificationRequest) async throws {
        if failNextAdd { failNextAdd = false; throw CocoaError(.fileWriteUnknown) }
        requests.removeAll { $0.identifier == request.identifier }
        requests.append(request)
        if let capacity, requests.count > capacity { requests.removeFirst(requests.count - capacity) }
    }
    func remove(_ identifiers: [String]) { requests.removeAll { identifiers.contains($0.identifier) } }
    func authorizationStatus() async -> UNAuthorizationStatus { .authorized }
    func requestPermission() async throws -> Bool { true }
}
