# DuaReminders

Hadith and Quran ayahs for daily life.

A native SwiftUI app with:

- Quranic duas
- Duas for heart purity
- Duas for sorrow and anxiety
- Duas for akhirah
- Duas for well-being
- Duas for worldly goodness and happiness
- Local reminder scheduling with rotating notification content

## Run on your Mac (native)

1. Open `DuaReminders.xcodeproj` in this folder in Xcode.
2. In the scheme menu (next to the Run/Stop controls), select **DuaRemindersMac**.
3. Set the destination to **My Mac** (or your Mac name).
4. Press **Run** (⌘R).

The **DuaReminders** scheme still builds the **iOS** app for the Simulator or a device.

## Run the iOS app (Simulator or device)

1. Open the same `DuaReminders.xcodeproj` in Xcode.
2. Select the **DuaReminders** scheme and an iPhone simulator (or a connected iPhone).
3. Press **Run**.

## Notes

- **DuaRemindersMac** and **DuaReminders** are separate targets; the Mac app uses bundle id `com.mriftee.DuaReminders.mac`.
- Saved reminder times recur every day. Each time uses seven repeating weekday notifications to vary the dua through the week; reminders continue while the app is closed.
- On Mac, if notifications are denied, allow them in **System Settings → Notifications** for **DuaRemindersMac**.

## Meanings and references

- All 31 duas include Arabic, transliteration, Bangla meaning, and English meaning.
- Quran references include the surah name in English and Bangla, surah number, ayah number or range, and a direct Quran.com link. The displayed Arabic is the supplication from the cited ayah(s).
- Hadith references identify the collection, book, hadith number, and direct Sunnah.com link. References use the numbering on the linked page; editions may use different numbering.
- The Bangla meanings are app-provided translations of the displayed Arabic, not quotations attributed to a named published translation.
- Search includes Bangla meanings, Bangla surah names, Arabic, transliteration, and source details. Newly scheduled notifications include both Bangla and English meanings.

## Reminders

- Enable up to three times and press **Save Reminders**. Identical times are combined into one daily reminder.
- Notification titles follow the selected local clock time: **Recite Morning Duas** from 05:00 to 11:59, **Recite Afternoon Duas** from 12:00 to 16:59, **Recite Evening Duas** from 17:00 to 20:59, and **Recite Night Duas** from 21:00 to 04:59. These are app labels, not calculations of prayer times or sunset.
- Each enabled time shows the exact notification title. Its bell button sends a test after five seconds without changing the saved schedule.
- Notifications request a banner and sound when the app is open as well as normal system delivery when it is closed. macOS notification settings and Focus still control presentation.
- Existing saved preferences migrate to the new schedule when the updated app launches. Disabling all times and saving cancels the app's scheduled reminders.

The implementation uses Apple's [calendar notification triggers](https://developer.apple.com/documentation/usernotifications/uncalendarnotificationtrigger) and [notification presentation delegate](https://developer.apple.com/documentation/usernotifications/unusernotificationcenterdelegate).

To validate reminder scheduling:

```sh
xcrun swiftc -module-cache-path /tmp/dua-module-cache DuaReminders/Models/DuaCategory.swift DuaReminders/Models/Dua.swift DuaReminders/Models/DuaLibrary.swift DuaReminders/Services/ReminderScheduler.swift Tests/ReminderChecks.swift -o /tmp/dua-reminder-checks
/tmp/dua-reminder-checks
```

## Validate the Dua Library

```sh
xcrun swiftc -module-cache-path /tmp/dua-module-cache DuaReminders/Models/DuaCategory.swift DuaReminders/Models/Dua.swift DuaReminders/Models/DuaLibrary.swift Tests/DuaLibraryChecks.swift -o /tmp/dua-library-checks
/tmp/dua-library-checks
```
