import SwiftUI

@main
struct WorkoutTrackerApp: App {
    @State private var store = WorkoutStore.live()
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(SettingsKey.theme) private var theme = AppTheme.blue

    init() {
        Appearance.apply()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                // Blue is drawn as the light appearance and Drip as the dark one
                // (see `Theme`), so this repaints the whole app, sheets and bars too.
                .preferredColorScheme(Theme.colorScheme(for: theme))
                .tint(Theme.accent)
                // The fixed-width columns (set number, dates) stop fitting past this.
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
                    store.refreshToday()
                }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { store.refreshToday() }
        }
    }
}
