import SwiftUI

@main
struct TieGuanApp: App {
    @StateObject private var store = AppStore()

    init() {
        ReminderManager.shared.setupForegroundPresentation()
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
                .tint(Theme.green)
        }
    }
}
