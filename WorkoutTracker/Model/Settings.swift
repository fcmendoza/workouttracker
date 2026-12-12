import Foundation

/// Design v7's Settings sheet, opened from the gear on a day. The choices are
/// kept in `UserDefaults` (read with `@AppStorage`), apart from the workout log.
enum SettingsKey {
    static let theme = "settings.theme"
    static let dayStep = "settings.dayStep"
    static let weightStep = "settings.weightStep"

    static let all = [theme, dayStep, weightStep]
}

/// The app's look. Blue is the original light palette; Drip is v7's dark purple
/// and pink one.
enum AppTheme: String, CaseIterable, Identifiable {
    case blue = "Blue"
    case drip = "Drip"

    var id: String { rawValue }
    var name: String { rawValue }
}

/// Where ‹ › go: the day before or after, or the nearest day with a workout.
enum DayStep: String, CaseIterable, Identifiable {
    case everyDay
    case workoutDays

    var id: String { rawValue }

    /// The label on the Settings segment.
    var label: String {
        switch self {
        case .everyDay: "Every day"
        case .workoutDays: "Workout days"
        }
    }
}

/// The −/+ weight buttons' step, in lb: 1 to 25, in ones up to 5 and fives above.
enum WeightStep {
    static let standard = 5
    static let range = 1...25

    /// The prototype's `decStep`: 25 → 20 … 10 → 5 → 4 … 1.
    static func smaller(than step: Int) -> Int {
        max(range.lowerBound, step - (step > 5 ? 5 : 1))
    }

    /// The prototype's `incStep`: 1 → 2 … 4 → 5 → 10 … 25.
    static func larger(than step: Int) -> Int {
        min(range.upperBound, step + (step >= 5 ? 5 : 1))
    }

    /// A stored value, kept in range.
    static func clamped(_ step: Int) -> Int {
        min(max(step, range.lowerBound), range.upperBound)
    }
}
