# DuaReminders

Hadith and Quran ayahs for daily life.

A native SwiftUI app with:

- Quranic duas
- Duas for heart purity
- Duas for sorrow and anxiety
- Duas for akhirah
- Duas for well-being
- Duas for worldly goodness and happiness
- Flexible daily reminders with per-reminder collection or individual-dua selection
- Persistent bookmarks and a personalized library based on reading activity
- Morning, evening, sleep, good character, and sadaqah collections
- Seven selected duas and remembrances for fear and distress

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
- One shared observable store keeps all tabs and windows in sync within the running app. Apple's built-in SQLite library saves each change transactionally to `~/Library/Application Support/com.mriftee.DuaReminders.mac/library.sqlite3`; there is no server, account, analytics service, or external package. Raw search text is never stored. Reminder preferences use a versioned UserDefaults document; legacy keys are retained for recovery.
- Each catalog dua now has an explicit stable string ID. Do not rename a published ID when changing a title, translation, or citation. Database schema version 1 stores bookmark state/dates, read counts, search-open counts, and last-read dates, not copies of the dua text. Unknown catalog IDs are ignored in views without deleting their saved data.
- Storage failures appear in the app with a retry button. A failed write does not falsely change the displayed bookmark state; unreadable databases and newer unknown schemas are not overwritten.

To validate persistence, ranking, reset behavior, and failed-write rollback (run on your Mac, outside a sandbox that blocks Swift compiler macros):

```sh
xcrun swiftc -swift-version 6 -module-cache-path /tmp/dua-module-cache DuaReminders/Models/DuaCategory.swift DuaReminders/Models/Dua.swift DuaReminders/Models/DuaLibrary.swift DuaReminders/Services/DuaActivityStore.swift Tests/DuaActivityChecks.swift -o /tmp/dua-activity-checks
/tmp/dua-activity-checks
```

The database uses SQLite [bound statement parameters](https://www.sqlite.org/c3ref/bind_blob.html) and [UPSERT](https://www.sqlite.org/lang_upsert.html) to preserve bookmarks and increment counts atomically.

## Compact Go-To Cards and Daily Duas (Mac 1.5)

- Go-To cards have a 76-point minimum height instead of 140, tighter padding, and a single reference/read-count footer. Long titles and citations can still wrap rather than overlap the bookmark button.
- Version 1.5 added 22 entries: 16 hadith supplications and six Quran entries, including the complete Al-Falaq and An-Nas. See the 1.6 context review below for current daily-use classification.
- New filters: **Morning**, **Evening**, **Before Sleep**, **After Sleep**, **Good Character**, and **Sadaqah**. Search also recognizes topic names and common Bangla terms, plus the spelling `sadakah`.
- Existing IDs, bookmarks, reading history, reminder times, and saved category keys are unchanged. Existing acceptance and parental-mercy prayers also appear under their relevant new themes.
- Version 1.5 used clock-based content preferences. Version 1.6 replaces this with explicit per-reminder selections; Automatic remains available as a separate mode.
- [Source notes for the added entries](docs/DAILY_DUA_SOURCES.md) record hadith numbers, books, ayah ranges, excerpt boundaries, and context. Sadaqah entries are not presented as an obligatory donation formula. The collection is not a complete morning/evening or bedtime checklist.

## Flexible Reminders and Content Context (Mac 1.6)

- The fixed three-slot editor is replaced with an add/remove list. Each reminder has its own local time, enabled state, and dropdown for a collection or individual daily-use entry. Reminders can be duplicated; copies start paused.
- **Evening Duas at 19:00** means exactly that collection at 7:00 PM, regardless of the global theme checkboxes or clock-based guesses. Explicit selections never fall back to an unrelated dua. Notifications open their selected collection or individual entry when clicked.
- **Include these dua themes** is now a horizontal checkbox strip used by **Automatic (selected themes)**. Automatic uses the existing morning/afternoon/evening/night convenience periods, not prayer-time or sunset calculations. If no matching daily-use content exists, Save shows an error instead of silently substituting content.
- Al-Ikhlas (112:1-4) is included in Morning, Evening, Before Sleep, and Quran. Al-Ikhlas, Al-Falaq, and An-Nas are labelled Quran recitations and have separately linked practice references: Abu Dawud 5082 and Bukhari 5017. In timed collections these three recitations are listed in chapter order.
- The Abu Awfa family prayer (Bukhari 1497) is retained under its original ID as a **historical example**, not a general daily invocation. It is excluded from ordinary browsing, recommendations, and all reminder choices. Existing bookmarks still open its historical context and source. This classification does not label the cited hadith invalid.
- Version 1.6 contained **53 daily-use entries plus one retained historical report**, all with Arabic, transliteration, English/Bangla meanings, and source references. This is a curated collection, not an exhaustive adhkar manual or a claim that every contextual question has been reviewed by a scholar.
- Search accepts words across the title and references, so phrases such as `surah ikhlas` or `bukhari 6306` find their entries without requiring the exact displayed title.

## Dhikr, Bedtime Verses, and Fear (Mac 1.6.001)

- Release versions now follow `major.feature.patch`, with a three-digit patch component: `1.6.001`, `1.6.002`, and so on. Reserve the middle component for substantial feature releases, such as `1.7.000`. Apple's internal build counter remains a separate increasing integer (8 for this release).
- The complete `Subhanallahi wa bihamdihi 'adada khalqihi...` remembrance is available in Morning and Evening. Muslim 2726a records three recitations in the morning; its evening placement is explicitly general remembrance, not a separate evening-specific narration or count.
- Before Sleep now includes the complete Ayatul Kursi (2:255, with Bukhari 2311) and all three final verses of Al-Baqarah (2:284-286). The latter entry explicitly distinguishes the requested three-verse reading from Bukhari 5009's specific report about the last **two** verses at night.
- Quran-recitation library cards show bounded Arabic/Bangla previews so long passages do not dominate browsing. Their detail views retain the complete text and meanings.
- **Fear & Distress** contains seven sourced entries for worry, uncertainty, provision, danger from people, severe distress, and continued well-being. Four entries reuse existing IDs; three are new. The collection is available in Library filters and reminder dropdowns, with English/Bangla search terms including `future` and `ভয়`.
- Seven is the size of this editorial selection, not a prescribed seven-part ritual, promised result, or repetition count. New remembrance entries are distinguished from Quran recitations and direct supplications.
- The catalog now has **59 daily-use entries plus one retained historical report** (33 Quran passages and 27 hadith-based records in total). All existing IDs, bookmark/history storage, and reminder settings are retained without a schema change.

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
- Each enabled reminder uses one repeating daily calendar notification. Reminders continue while the app is closed; their selected content remains the same until edited, rather than rotating weekly.
- On Mac, if notifications are denied, allow them in **System Settings → Notifications** for **DuaRemindersMac**.

## Meanings and references

- All 60 catalog records (59 daily-use, one historical) include Arabic, transliteration, Bangla meaning, and English meaning.
- Quran references include the surah name in English and Bangla, surah number, ayah number or range, and a direct Quran.com link. The displayed Arabic is the supplication excerpt or complete recitation identified by the entry.
- Hadith references identify the collection, book, hadith number, and direct Sunnah.com link. References use the numbering on the linked page; editions may use different numbering.
- The Bangla meanings are app-provided translations of the displayed Arabic, not quotations attributed to a named published translation.
- Search includes Bangla meanings, Bangla surah names, Arabic, transliteration, main references, and supporting practice references. Individual-dua notifications include Arabic, Bangla, and English; collection notifications name their collection and summarize its entries.

## Reminders

- Press **Add Reminder**, select a time and collection/dua, and press **Save Reminders**. There is no app-imposed reminder count cap; automated planner/storage tests cover 500 entries. Different selections at the same time are allowed; exact enabled time/selection duplicates are rejected.
- System notification queues are finite. The app does not promise literally unlimited OS notifications: it reads pending requests back after scheduling, detects rejection or silent eviction, and attempts to restore the previous schedule instead of reporting an incomplete schedule as saved. Failures restoring that schedule are reported explicitly. Pending notifications outside the app's reminder namespace are also protected. There is no hardcoded assumed macOS queue size.
- Each row shows its notification title. The bell sends a five-second test of that row's selection without changing saved preferences; test scheduling also checks for eviction of existing notifications.
- Notifications request a banner and sound when the app is open as well as normal system delivery when it is closed. iOS/macOS notification settings, Scheduled Summary, and Focus still control presentation.
- Existing three-slot preferences migrate to `reminderConfigurationV2` only after successful scheduling/saving. Times, enabled flags, and chosen themes are retained; the original seven preference keys are left untouched. Legacy duplicate enabled times keep the former single-notification behavior by retaining the extra row paused. Corrupt or newer settings are not replaced by defaults.
- Pausing/removing reminders and pressing Save cancels their notifications. Saving an empty list keeps it empty on future launches. Add/Save controls stay visible while scrolling. There is no new background agent, remote service, or login item.

The implementation uses Apple's [calendar notification triggers](https://developer.apple.com/documentation/usernotifications/uncalendarnotificationtrigger) and [notification presentation delegate](https://developer.apple.com/documentation/usernotifications/unusernotificationcenterdelegate).

To validate reminder scheduling:

```sh
xcrun swiftc -swift-version 6 -module-cache-path /tmp/dua-module-cache DuaReminders/Models/DuaCategory.swift DuaReminders/Models/Dua.swift DuaReminders/Models/DuaLibrary.swift DuaReminders/Services/ReminderScheduler.swift Tests/ReminderChecks.swift -o /tmp/dua-reminder-checks
/tmp/dua-reminder-checks
```

## Validate the Dua Library

```sh
xcrun swiftc -module-cache-path /tmp/dua-module-cache DuaReminders/Models/DuaCategory.swift DuaReminders/Models/Dua.swift DuaReminders/Models/DuaLibrary.swift Tests/DuaLibraryChecks.swift -o /tmp/dua-library-checks
/tmp/dua-library-checks
```
