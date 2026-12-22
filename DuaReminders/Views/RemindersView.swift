import SwiftUI
import UserNotifications
#if os(iOS)
import UIKit
#endif

struct RemindersView: View {
    let duas: [Dua]

    @Environment(\.scenePhase) private var scenePhase
    @State private var preferences = ReminderPreferences.defaults
    @State private var savedPreferences: ReminderPreferences?
    @State private var authorizationStatus: UNAuthorizationStatus = .notDetermined
    @State private var statusMessage = ""
    @State private var errorMessage: String?
    @State private var loadError: String?
    @State private var isWorking = false
    @State private var hasLoaded = false

    private var hasChanges: Bool { savedPreferences != preferences }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                notificationStatus

                if let error = loadError ?? errorMessage {
                    HStack(alignment: .top, spacing: 12) {
                        Label(error, systemImage: "exclamationmark.triangle")
                            .foregroundStyle(.red)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                        if loadError != nil {
                            Button { loadPreferences() } label: { Image(systemName: "arrow.clockwise") }
                                .help("Retry loading saved reminders")
                                .accessibilityLabel("Retry loading saved reminders")
                        }
                    }
                    .font(.callout)
                }

                if !hasLoaded {
                    ProgressView().frame(maxWidth: .infinity, minHeight: 100)
                } else if loadError == nil {
                    themes.disabled(isWorking)
                    Divider()
                    if preferences.reminders.isEmpty {
                        ContentUnavailableView("No Reminders", systemImage: "bell.slash")
                            .frame(maxWidth: .infinity, minHeight: 180)
                    } else {
                        LazyVStack(spacing: 10) {
                            ForEach(Array(preferences.reminders.enumerated()), id: \.element.id) { index, reminder in
                                ReminderEditorRow(number: index + 1, reminder: reminderBinding(reminder), duas: duas,
                                                  onTest: { Task { await test(reminder) } },
                                                  onDuplicate: { duplicate(reminder) },
                                                  onDelete: { preferences.reminders.removeAll { $0.id == reminder.id } })
                            }
                        }
                        .disabled(isWorking)
                    }
                }
            }
            .padding(20)
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            header
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Color.themeCanvas)
        }
        .background(Color.themeCanvas.ignoresSafeArea())
        .navigationTitle("Reminders")
        .task {
            await ReminderScheduler.shared.restoreSavedScheduleIfNeeded(duas: duas)
            loadPreferences()
            await refreshStatus()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                Task {
                    if !hasChanges { loadPreferences() }
                    await refreshStatus()
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("Daily Reminders")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(Color.themeInk)
                Spacer()
                Text(!hasLoaded ? "Loading..." : loadError != nil ? "Unavailable" : "\(preferences.enabledReminders.count) enabled")
                    .font(.callout).monospacedDigit()
                    .foregroundStyle(Color.themeMuted)
            }
            HStack(spacing: 12) {
                Button("Add Reminder", systemImage: "plus") { addReminder() }
                    .buttonStyle(.bordered)
                    .disabled(isWorking || !hasLoaded || loadError != nil)
                Button(isWorking ? "Saving..." : "Save Reminders", systemImage: "checkmark") {
                    Task { await save() }
                }
                .buttonStyle(.borderedProminent)
                .disabled(isWorking || !hasLoaded || loadError != nil)
                if hasChanges && hasLoaded && loadError == nil {
                    Button {
                        preferences = savedPreferences ?? .defaults
                        errorMessage = nil
                    } label: { Image(systemName: "arrow.uturn.backward") }
                    .buttonStyle(.borderless)
                    .help("Discard unsaved changes")
                    .accessibilityLabel("Discard unsaved changes")
                    .disabled(isWorking)
                }
            }
            if hasChanges && hasLoaded && loadError == nil {
                Text("Unsaved changes").font(.caption).foregroundStyle(Color.themeMuted)
            }
        }
    }

    private var notificationStatus: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(permissionTitle, systemImage: permissionSymbol)
                .font(.callout.weight(.medium))
                .foregroundStyle(Color.themeInk)
            if !statusMessage.isEmpty {
                Text(statusMessage).font(.callout).foregroundStyle(Color.themeMuted)
            }
            if authorizationStatus == .denied {
                #if os(macOS)
                Text("Notifications are blocked in System Settings > Notifications > DuaRemindersMac.")
                    .font(.footnote).foregroundStyle(Color.themePrimary)
                #else
                if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
                    Link(destination: url) { Label("Notification Settings", systemImage: "gearshape") }
                }
                #endif
            }
        }
    }

    private var themes: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Include these dua themes").font(.headline).foregroundStyle(Color.themeInk)
            ScrollView(.horizontal) {
                HStack(spacing: 14) {
                    ForEach(DuaCategory.allCases) { category in
                        Toggle(isOn: categoryBinding(category)) {
                            Label(category.title, systemImage: category.symbol)
                                .font(.callout)
                                .foregroundStyle(category.tint)
                                .fixedSize()
                        }
                        #if os(macOS)
                        .toggleStyle(.checkbox)
                        #else
                        .toggleStyle(.button)
                        #endif
                        .padding(.vertical, 8)
                        .tint(category.tint)
                    }
                }
                .padding(.bottom, 4)
            }
        }
    }

    private var permissionTitle: String {
        switch authorizationStatus {
        case .authorized, .provisional, .ephemeral: return "Notifications are ready"
        case .denied: return "Notifications are blocked"
        case .notDetermined: return "Permission needed"
        @unknown default: return "Notification status unknown"
        }
    }

    private var permissionSymbol: String {
        switch authorizationStatus {
        case .authorized, .provisional, .ephemeral: return "checkmark.circle.fill"
        case .denied: return "xmark.circle.fill"
        default: return "bell.circle"
        }
    }

    private func categoryBinding(_ category: DuaCategory) -> Binding<Bool> {
        Binding(get: { preferences.selectedCategories.contains(category) }, set: { selected in
            if selected { preferences.selectedCategories.insert(category) }
            else { preferences.selectedCategories.remove(category) }
        })
    }

    private func reminderBinding(_ reminder: DuaReminder) -> Binding<DuaReminder> {
        Binding(get: { preferences.reminders.first { $0.id == reminder.id } ?? reminder }, set: { updated in
            // A native picker can finish editing after its row has been removed.
            guard let index = preferences.reminders.firstIndex(where: { $0.id == reminder.id }) else { return }
            preferences.reminders[index] = updated
        })
    }

    private func addReminder() {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: Date().addingTimeInterval(300))
        var minuteOfDay = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        let used = Set(preferences.reminders.filter { $0.selection == .automatic }.map { $0.hour * 60 + $0.minute })
        for _ in 0..<1440 {
            if !used.contains(minuteOfDay) { break }
            minuteOfDay = (minuteOfDay + 1) % 1440
        }
        preferences.reminders.append(DuaReminder(hour: minuteOfDay / 60, minute: minuteOfDay % 60))
    }

    private func duplicate(_ reminder: DuaReminder) {
        var copy = reminder
        copy.id = UUID().uuidString
        copy.isEnabled = false
        preferences.reminders.append(copy)
    }

    private func loadPreferences() {
        do {
            let loaded = try ReminderStore.load()
            preferences = loaded
            savedPreferences = ReminderStore.hasSavedPreferences() ? loaded : nil
            loadError = nil
        } catch {
            loadError = error.localizedDescription
        }
        hasLoaded = true
    }

    @MainActor
    private func save() async {
        guard !isWorking, loadError == nil else { return }
        isWorking = true
        errorMessage = nil
        defer { isWorking = false }
        do {
            _ = try ReminderPlan.requests(using: preferences, duas: duas)
            if !preferences.enabledReminders.isEmpty {
                guard try await requestPermission() else { return }
            }
            let count = try await ReminderScheduler.shared.schedule(using: preferences, duas: duas)
            try ReminderStore.save(preferences)
            savedPreferences = preferences
            statusMessage = count == 0 ? "Reminders are off." : "\(count) daily reminder\(count == 1 ? "" : "s") saved."
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    @MainActor
    private func test(_ reminder: DuaReminder) async {
        guard !isWorking else { return }
        isWorking = true
        errorMessage = nil
        defer { isWorking = false }
        do {
            _ = try ReminderPlan.content(for: reminder, preferences: preferences, duas: duas)
            guard try await requestPermission() else { return }
            try await ReminderScheduler.shared.sendTest(for: reminder, preferences: preferences, duas: duas)
            statusMessage = "Test in 5 seconds: \(ReminderPlan.title(for: reminder, duas: duas))."
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    @MainActor
    private func requestPermission() async throws -> Bool {
        let allowed = try await ReminderScheduler.shared.requestPermissionIfNeeded()
        authorizationStatus = await ReminderScheduler.shared.authorizationStatus()
        if !allowed { errorMessage = "Allow notifications in system settings to receive reminders." }
        return allowed
    }

    @MainActor
    private func refreshStatus() async {
        authorizationStatus = await ReminderScheduler.shared.authorizationStatus()
        let count = await ReminderScheduler.shared.pendingReminderCount()
        guard !isWorking else { return }
        if let error = ReminderScheduler.shared.lastScheduleError { errorMessage = error }
        statusMessage = count > 0 ? "Daily reminders are active." : "No reminders scheduled."
    }
}

private struct ReminderEditorRow: View {
    let number: Int
    @Binding var reminder: DuaReminder
    let duas: [Dua]
    let onTest: () -> Void
    let onDuplicate: () -> Void
    let onDelete: () -> Void

    private var eligibleDuas: [Dua] { duas.filter(\.isDailyUse).sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending } }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Toggle("Reminder \(number)", isOn: $reminder.isEnabled)
                    .foregroundStyle(Color.themeInk)
                    .font(.headline)
                    #if os(macOS)
                    .toggleStyle(.checkbox)
                    #endif
                Spacer(minLength: 0)
                tool("bell.badge", title: "Test reminder \(number)", action: onTest)
                tool("plus.square.on.square", title: "Duplicate reminder \(number)", action: onDuplicate)
                Button(role: .destructive, action: onDelete) {
                    Image(systemName: "trash").frame(width: 32, height: 32)
                }
                .buttonStyle(.borderless)
                .help("Remove reminder \(number)")
                .accessibilityLabel("Remove reminder \(number)")
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 14) {
                    timePicker.fixedSize()
                    selectionPicker.frame(minWidth: 220, maxWidth: .infinity)
                }
                VStack(alignment: .leading, spacing: 10) {
                    timePicker
                    selectionPicker.frame(maxWidth: .infinity)
                }
            }
            Text(ReminderPlan.title(for: reminder, duas: duas))
                .font(.caption)
                .foregroundStyle(Color.themeMuted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.themePrimary.opacity(0.12)))
    }

    private var timePicker: some View {
        DatePicker("Time", selection: $reminder.time, displayedComponents: .hourAndMinute)
            .datePickerStyle(.compact)
            .accessibilityLabel("Time for reminder \(number)")
    }

    private var selectionPicker: some View {
        Picker("Dua", selection: $reminder.selection) {
            Text("Automatic (selected themes)").tag(ReminderSelection.automatic)
            Section("Collections") {
                ForEach(DuaCategory.allCases) { category in
                    Text(ReminderSelection.category(category).title(in: duas)).tag(ReminderSelection.category(category))
                }
            }
            Section("Individual Duas and Recitations") {
                ForEach(eligibleDuas) { dua in
                    Text(dua.title).tag(ReminderSelection.dua(dua.id))
                }
            }
            if case let .dua(id) = reminder.selection, !eligibleDuas.contains(where: { $0.id == id }) {
                Text("Unavailable for daily reminders").tag(reminder.selection)
            }
        }
        .pickerStyle(.menu)
        .help(reminder.selection.title(in: duas))
        .accessibilityLabel("Dua or collection for reminder \(number)")
    }

    private func tool(_ symbol: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { Image(systemName: symbol).frame(width: 32, height: 32) }
            .buttonStyle(.borderless)
            .help(title)
            .accessibilityLabel(title)
    }
}
