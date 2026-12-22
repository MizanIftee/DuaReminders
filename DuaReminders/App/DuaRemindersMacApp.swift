import SwiftUI

@main
struct DuaRemindersMacApp: App {
    init() {
        _ = ReminderScheduler.shared
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .defaultSize(width: 960, height: 700)
    }
}
