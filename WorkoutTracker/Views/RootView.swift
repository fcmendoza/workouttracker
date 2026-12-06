import SwiftUI

/// The screens a tab's navigation stack can push.
enum Route: Hashable {
    case day(String)
    case exercise(day: String, entry: String)
}

enum AppTab: Hashable {
    case today, history, progress
}

struct RootView: View {
    @Environment(WorkoutStore.self) private var store
    @State private var tab: AppTab = .today
    @State private var todayPath: [Route] = []
    @State private var historyPath: [Route] = []

    var body: some View {
        TabView(selection: selection) {
            NavigationStack(path: $todayPath) {
                DayView(date: store.today, path: $todayPath, inTodayTab: true)
                    .navigationDestination(for: Route.self) { destination($0, path: $todayPath, inTodayTab: true) }
            }
            .tabItem { Label("Today", image: "IconList") }
            .tag(AppTab.today)

            NavigationStack(path: $historyPath) {
                HistoryView(path: $historyPath)
                    .navigationDestination(for: Route.self) { destination($0, path: $historyPath, inTodayTab: false) }
            }
            .tabItem { Label("History", image: "IconHistory") }
            .tag(AppTab.history)

            NavigationStack {
                ProgressScreen()
            }
            .tabItem { Label("Progress", image: "IconCharts") }
            .tag(AppTab.progress)
        }
    }

    /// Tapping the tab you're already on goes back to its first screen.
    private var selection: Binding<AppTab> {
        Binding {
            tab
        } set: { new in
            if new == tab {
                switch new {
                case .today: todayPath.removeAll()
                case .history: historyPath.removeAll()
                case .progress: break
                }
            }
            tab = new
        }
    }

    @ViewBuilder
    private func destination(_ route: Route, path: Binding<[Route]>, inTodayTab: Bool) -> some View {
        switch route {
        case .day(let date):
            DayView(date: date, path: path, inTodayTab: inTodayTab)
        case .exercise(let day, let entry):
            ExerciseView(date: day, entryID: entry)
        }
    }
}
