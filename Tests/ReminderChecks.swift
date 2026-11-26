import Foundation
import UserNotifications

@main
enum ReminderChecks {
    static func main() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Dhaka")!
        func time(_ hour: Int, _ minute: Int = 0) -> Date {
            calendar.date(from: DateComponents(year: 2026, month: 11, day: 19, hour: hour, minute: minute))!
        }

        for (hour, expected) in [(0, "Night"), (4, "Night"), (5, "Morning"), (11, "Morning"),
                                 (12, "Afternoon"), (16, "Afternoon"), (17, "Evening"),
                                 (18, "Evening"), (20, "Evening"), (21, "Night"), (23, "Night")] {
            precondition(ReminderPeriod.at(time(hour), calendar: calendar).notificationTitle == "Recite \(expected) Duas")
        }

        var preferences = ReminderPreferences.defaults
        preferences.morningEnabled = false
        preferences.eveningEnabled = true
        preferences.nightEnabled = false
        preferences.eveningTime = time(18)
        let evening = ReminderPlan.requests(using: preferences, duas: DuaLibrary.all, calendar: calendar)
        precondition(evening.count == 7)
        precondition(Set(evening.map(\.identifier)).count == 7)
        precondition(Set(evening.map { $0.content.subtitle }).count == 7, "Duas should vary through the week")

        for (index, request) in evening.enumerated() {
            precondition(request.content.title == "Recite Evening Duas")
            precondition(request.content.sound != nil)
            precondition(request.content.body.unicodeScalars.contains { (0x0980...0x09FF).contains($0.value) })
            let trigger = request.trigger as! UNCalendarNotificationTrigger
            precondition(trigger.repeats)
            precondition(trigger.dateComponents.weekday == index + 1)
            precondition(trigger.dateComponents.hour == 18 && trigger.dateComponents.minute == 0)
            precondition(trigger.dateComponents.year == nil && trigger.dateComponents.month == nil && trigger.dateComponents.day == nil)
            let next = calendar.nextDate(after: time(18, 1), matching: trigger.dateComponents, matchingPolicy: .nextTime)!
            precondition(next > time(18, 1), "Past times must have a future occurrence")
            let monthsLater = calendar.date(byAdding: .day, value: 65, to: time(18))!
            precondition(calendar.nextDate(after: monthsLater, matching: trigger.dateComponents, matchingPolicy: .nextTime)! > monthsLater)
        }

        // The selected clock time determines the message even in a differently named legacy slot.
        preferences.morningEnabled = true
        preferences.eveningEnabled = false
        preferences.morningTime = time(18, 15)
        let reassigned = ReminderPlan.requests(using: preferences, duas: DuaLibrary.all, calendar: calendar)
        precondition(reassigned.allSatisfy { $0.content.title == "Recite Evening Duas" })
        precondition(reassigned.allSatisfy { ($0.trigger as! UNCalendarNotificationTrigger).dateComponents.minute == 15 })

        preferences.eveningEnabled = true
        preferences.nightEnabled = true
        preferences.morningTime = time(7)
        preferences.eveningTime = time(18)
        preferences.nightTime = time(22)
        let allSlots = ReminderPlan.requests(using: preferences, duas: DuaLibrary.all, calendar: calendar)
        precondition(allSlots.count == 21 && Set(allSlots.map(\.identifier)).count == 21)
        preferences.nightTime = time(18)
        precondition(ReminderPlan.requests(using: preferences, duas: DuaLibrary.all, calendar: calendar).count == 14, "Identical times should not notify twice")

        preferences.selectedCategories = [.wellbeing]
        let allowedTitles = Set(DuaLibrary.all.filter { $0.categories.contains(.wellbeing) }.map(\.title))
        precondition(ReminderPlan.requests(using: preferences, duas: DuaLibrary.all, calendar: calendar).allSatisfy {
            allowedTitles.contains($0.content.subtitle)
        })
        preferences.selectedCategories = []
        precondition(!ReminderPlan.requests(using: preferences, duas: DuaLibrary.all, calendar: calendar).isEmpty)
        precondition(ReminderPlan.requests(using: preferences, duas: [], calendar: calendar).isEmpty)
        preferences.morningEnabled = false
        preferences.eveningEnabled = false
        preferences.nightEnabled = false
        precondition(ReminderPlan.requests(using: preferences, duas: DuaLibrary.all, calendar: calendar).isEmpty)

        let existing = ["dua-reminder-0-Evening Dua", evening[0].identifier, "other-notification", "dua-test-preview"]
        let obsolete = ReminderPlan.obsoleteIdentifiers(in: existing, keeping: Set(evening.map(\.identifier)))
        precondition(obsolete == ["dua-reminder-0-Evening Dua"], "Remove legacy reminders without touching other notifications")
        precondition(ReminderPlan.obsoleteIdentifiers(in: existing, keeping: []).count == 2, "Disabling all reminders must cancel both old and new schedules")
        print("PASS: time-based titles, 18:00 evening notifications, weekly rotation and ongoing recurrence, disabled and duplicate times, categories, empty library, and legacy cleanup")
    }
}
