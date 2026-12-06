import SwiftUI

@main
struct WorkoutTrackerApp: App {
    @State private var store = WorkoutStore.live()
    @Environment(\.scenePhase) private var scenePhase

    init() {
        Appearance.apply()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .preferredColorScheme(.light)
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
