import SwiftUI

@main
struct WorkoutTrackerApp: App {
    @State private var store = WorkoutStore.live()
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(SettingsKey.theme) private var theme = AppTheme.blue

    init() {
        AppTheme.migrate()
        Appearance.apply(AppTheme(rawValue: UserDefaults.standard.string(forKey: SettingsKey.theme) ?? "") ?? .blue)
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .tint(Theme.accent)
                // `Theme`'s colours read the theme from here; the colour scheme
                // gives the status bar and keyboard light or dark.
                .environment(\.appTheme, theme)
                .preferredColorScheme(Palette.of(theme).colorScheme)
                .onChange(of: theme) { _, theme in Appearance.apply(theme) }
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
