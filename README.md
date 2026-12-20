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
- Persistent bookmarks and a personalized library based on reading activity

## Run on your Mac (native)

1. Open `DuaReminders.xcodeproj` in this folder in Xcode.
2. In the scheme menu (next to the Run/Stop controls), select **DuaRemindersMac**.
3. Set the destination to **My Mac** (or your Mac name).
4. Press **Run** (⌘R).

The **DuaReminders** scheme still builds the **iOS** app for the Simulator or a device.

## Bookmarks and Your Library (Mac 1.4)

- Bookmark or unbookmark any dua using its bookmark icon on the Library, Quran, or detail view. The **Bookmarks** tab lists saved duas, newest saved first, with multilingual search.
- **Your Go-To Duas** appears at the beginning of the Library after you bookmark or open a dua. It provides up to three shortcuts; the complete collection remains below it. Suggestions are hidden while searching or filtering a category.
- The default **For You** order puts explicit bookmarks first, then ranks by `read count + 2 * search-result opens`, breaking ties by most recent reading, most recent bookmark, and original library order. A search-result open counts as one read as well as one search open. Merely typing a search or displaying a result does not affect ranking.
- A read means opening the detail view, counted once per navigation visit. There is no reading-duration or background tracking. You can choose **Most Read**, **Recently Read**, or **Title** from the Library's sort menu.
- **Clear Reading History** in that menu resets read/search-open counts and last-read dates but keeps bookmarks. This action asks for confirmation.
- One shared observable store keeps all tabs and windows in sync within the running app. Apple's built-in SQLite library saves each change transactionally to `~/Library/Application Support/com.mriftee.DuaReminders.mac/library.sqlite3`; there is no server, account, analytics service, or external package. Raw search text is never stored. Reminder preferences remain in their existing UserDefaults keys.
- Each catalog dua now has an explicit stable string ID. Do not rename a published ID when changing a title, translation, or citation. Database schema version 1 stores bookmark state/dates, read counts, search-open counts, and last-read dates, not copies of the dua text. Unknown catalog IDs are ignored in views without deleting their saved data.
- Storage failures appear in the app with a retry button. A failed write does not falsely change the displayed bookmark state; unreadable databases and newer unknown schemas are not overwritten.

To validate persistence, ranking, reset behavior, and failed-write rollback (run on your Mac, outside a sandbox that blocks Swift compiler macros):

```sh
xcrun swiftc -swift-version 6 -module-cache-path /tmp/dua-module-cache DuaReminders/Models/DuaCategory.swift DuaReminders/Models/Dua.swift DuaReminders/Models/DuaLibrary.swift DuaReminders/Services/DuaActivityStore.swift Tests/DuaActivityChecks.swift -o /tmp/dua-activity-checks
/tmp/dua-activity-checks
```

The database uses SQLite [bound statement parameters](https://www.sqlite.org/c3ref/bind_blob.html) and [UPSERT](https://www.sqlite.org/lang_upsert.html) to preserve bookmarks and increment counts atomically.

## Install on your iPhone

Requires an iPhone running **iOS 17 or later**, a Mac, and Xcode with iOS support.

1. Open `DuaReminders.xcodeproj` and select the **DuaReminders** scheme, not **DuaRemindersMac**.
2. Add your Apple Account in **Xcode > Settings > Apple Accounts** (called **Accounts** in some Xcode versions).
3. Select the **DuaReminders** target, open **Signing & Capabilities**, enable **Automatically manage signing**, and choose your team. A free **Personal Team** works for personal testing.
4. Connect and unlock your iPhone, accept **Trust This Computer**, and select your iPhone as the run destination.
5. Enable **Settings > Privacy & Security > Developer Mode** on the iPhone when prompted. Restart and confirm.
6. Press **Run** (Command-R). Xcode signs, builds, and installs the app.

Free Personal Team provisioning expires after **7 days**; rebuild and run from Xcode to renew it. A Mac DMG cannot be installed on an iPhone.

See [the complete iPhone installation and troubleshooting guide](docs/INSTALL_ON_IPHONE.md) for signing errors, simulator setup, and testing evening reminders. Signing is intentionally not tied to anyone's private Apple Account in this repository.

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
- Notifications request a banner and sound when the app is open as well as normal system delivery when it is closed. iOS/macOS notification settings, Scheduled Summary, and Focus still control presentation.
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
