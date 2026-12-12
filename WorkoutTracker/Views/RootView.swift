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
    @State private var progressPath: [Route] = []
    /// The day the Today tab's first screen has stepped or jumped to. nil is today.
    @State private var todayShown: String?

    var body: some View {
        TabView(selection: selection) {
            NavigationStack(path: $todayPath) {
                DayView(home: store.today, shown: $todayShown, path: $todayPath, isTodayRoot: true)
                    .navigationDestination(for: Route.self) { destination($0, path: $todayPath) }
            }
            .tabItem { Label("Today", image: "IconList") }
            .tag(AppTab.today)

            NavigationStack(path: $historyPath) {
                HistoryView(path: $historyPath)
                    .navigationDestination(for: Route.self) { destination($0, path: $historyPath) }
            }
            .tabItem { Label("History", image: "IconHistory") }
            .tag(AppTab.history)

            NavigationStack(path: $progressPath) {
                ProgressScreen()
                    .navigationDestination(for: Route.self) { destination($0, path: $progressPath) }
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
                case .today:
                    todayPath.removeAll()
                    todayShown = nil
                case .history: historyPath.removeAll()
                case .progress: progressPath.removeAll()
                }
            }
            tab = new
        }
    }

    @ViewBuilder
    private func destination(_ route: Route, path: Binding<[Route]>) -> some View {
        switch route {
        case .day(let date):
            PushedDayView(date: date, path: path)
        case .exercise(let day, let entry):
            ExerciseView(date: day, entryID: entry)
        }
    }
}

/// A day opened from History or Progress. It keeps the day ‹ › or the date picker moved it to.
private struct PushedDayView: View {
    let date: String
    @Binding var path: [Route]
    @State private var shown: String?

    var body: some View {
        DayView(home: date, shown: $shown, path: $path, isTodayRoot: false)
    }
}
