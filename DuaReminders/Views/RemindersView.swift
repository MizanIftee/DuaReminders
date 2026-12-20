import SwiftUI
import UserNotifications
#if os(iOS)
import UIKit
#endif

struct RemindersView: View {
    let duas: [Dua]

    @Environment(\.scenePhase) private var scenePhase
    @State private var preferences = ReminderStore.load()
    @State private var authorizationStatus: UNAuthorizationStatus = .notDetermined
    @State private var statusMessage = ""
    @State private var isWorking = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Reminders")
                        .font(.system(size: 32, weight: .bold, design: .serif))
                        .foregroundStyle(Color.themeInk)
                }

                reminderStateCard
                categoriesCard
                    .disabled(isWorking)
                timesCard
                    .disabled(isWorking)

                Button {
                    Task {
                        await scheduleReminders()
                    }
                } label: {
                    Label(isWorking ? "Saving..." : "Save Reminders", systemImage: "bell.badge")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .font(.headline)
                        .foregroundStyle(.white)
                        .background(Color.themePrimary)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .buttonStyle(.plain)
                .disabled(isWorking)
            }
            .padding(20)
        }
        .background(Color.themeCanvas.ignoresSafeArea())
        .navigationTitle("Reminders")
        .task {
            await ReminderScheduler.shared.restoreSavedScheduleIfNeeded(duas: duas)
            await refreshStatus()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                Task { await refreshStatus() }
            }
        }
    }

    private var reminderStateCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(permissionTitle, systemImage: permissionSymbol)
                .font(.headline)
                .foregroundStyle(Color.themeInk)

            if !statusMessage.isEmpty {
                Text(statusMessage)
                    .foregroundStyle(Color.themeMuted)
            }

            if authorizationStatus == .denied {
                Group {
                    #if os(macOS)
                    Text("Notifications are blocked. Enable them in System Settings → Notifications → DuaRemindersMac.")
                    #else
                    Text("Notifications are blocked for Dua Reminders.")
                    #endif
                }
                .font(.footnote)
                .foregroundStyle(Color.themePrimary)

                #if os(iOS)
                if let settingsURL = URL(string: UIApplication.openNotificationSettingsURLString) {
                    Link(destination: settingsURL) {
                        Label("Notification Settings", systemImage: "gearshape")
                    }
                    .buttonStyle(.bordered)
                }
                #endif
            }
        }
        .padding(18)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var categoriesCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Include these dua themes")
                .font(.headline)
                .foregroundStyle(Color.themeInk)

            ForEach(DuaCategory.allCases) { category in
                Toggle(isOn: binding(for: category)) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(category.title)
                            .foregroundStyle(Color.themeInk)
                        Text(category.subtitle)
                            .font(.footnote)
                            .foregroundStyle(Color.themeMuted)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .tint(category.tint)
            }
        }
        .padding(18)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var timesCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Reminder times")
                .font(.headline)
                .foregroundStyle(Color.themeInk)

            ReminderTimeRow(title: "Reminder 1", isEnabled: $preferences.morningEnabled, time: $preferences.morningTime, tint: .themePrimary) {
                Task { await testNotification(at: preferences.morningTime) }
            }
            ReminderTimeRow(title: "Reminder 2", isEnabled: $preferences.eveningEnabled, time: $preferences.eveningTime, tint: .themeSecondary) {
                Task { await testNotification(at: preferences.eveningTime) }
            }
            ReminderTimeRow(title: "Reminder 3", isEnabled: $preferences.nightEnabled, time: $preferences.nightTime, tint: .themeGold) {
                Task { await testNotification(at: preferences.nightTime) }
            }
        }
        .padding(18)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var permissionTitle: String {
        switch authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return "Notifications are ready"
        case .denied:
            return "Notifications are blocked"
        case .notDetermined:
            return "Permission needed"
        @unknown default:
            return "Notification status unknown"
        }
    }

    private var permissionSymbol: String {
        switch authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return "checkmark.circle.fill"
        case .denied:
            return "xmark.circle.fill"
        case .notDetermined:
            return "bell.circle"
        @unknown default:
            return "questionmark.circle"
        }
    }

    private func binding(for category: DuaCategory) -> Binding<Bool> {
        Binding(
            get: { preferences.selectedCategories.contains(category) },
            set: { isEnabled in
                if isEnabled {
                    preferences.selectedCategories.insert(category)
                } else {
                    preferences.selectedCategories.remove(category)
                }
            }
        )
    }

    @MainActor
    private func scheduleReminders() async {
        guard !isWorking else { return }
        isWorking = true
        defer { isWorking = false }

        do {
            if !preferences.enabledSlots().isEmpty {
                guard try await requestPermission() else { return }
            }

            let count = try await ReminderScheduler.shared.schedule(using: preferences, duas: duas)
            ReminderStore.save(preferences)
            statusMessage = count == 0
                ? "Reminders are off."
                : "\(count / 7) daily reminder\(count == 7 ? "" : "s") saved."
        } catch {
            statusMessage = "Scheduling failed: \(error.localizedDescription)"
        }
    }

    @MainActor
    private func testNotification(at time: Date) async {
        guard !isWorking else { return }
        isWorking = true
        defer { isWorking = false }
        do {
            guard try await requestPermission() else { return }
            let matching = duas.filter { !preferences.selectedCategories.isDisjoint(with: $0.categories) }
            guard let dua = (matching.isEmpty ? duas : matching).first else { return }
            try await ReminderScheduler.shared.sendTest(at: time, dua: dua)
            statusMessage = "Test in 5 seconds: \(ReminderPeriod.at(time).notificationTitle)."
        } catch {
            statusMessage = "Test failed: \(error.localizedDescription)"
        }
    }

    @MainActor
    private func requestPermission() async throws -> Bool {
        let isAllowed = try await ReminderScheduler.shared.requestPermissionIfNeeded()
        authorizationStatus = await ReminderScheduler.shared.authorizationStatus()
        if !isAllowed {
            statusMessage = "Allow notifications in Settings to receive reminders."
        }
        return isAllowed
    }

    @MainActor
    private func refreshStatus() async {
        authorizationStatus = await ReminderScheduler.shared.authorizationStatus()
        let count = await ReminderScheduler.shared.pendingReminderCount()
        guard !isWorking else { return }
        if let error = ReminderScheduler.shared.lastScheduleError {
            statusMessage = "Scheduling failed: \(error)"
        } else {
            statusMessage = count > 0 ? "Daily reminders are active." : "No reminders scheduled."
        }
    }
}

private struct ReminderTimeRow: View {
    let title: String
    @Binding var isEnabled: Bool
    @Binding var time: Date
    let tint: Color
    let onTest: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Toggle(isOn: $isEnabled) {
                Text(title)
                    .foregroundStyle(Color.themeInk)
            }
            .tint(tint)

            if isEnabled {
                HStack(spacing: 12) {
                    DatePicker(title, selection: $time, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.compact)
                        .labelsHidden()
                        .accessibilityLabel("\(title) time")
                    Spacer()
                    Button(action: onTest) {
                        Image(systemName: "bell.badge")
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.borderless)
                    .help("Send a test notification for this time")
                    .accessibilityLabel("Test \(title)")
                }

                Text(ReminderPeriod.at(time).notificationTitle)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(tint)
            }
        }
        .padding(14)
        .background(tint.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
