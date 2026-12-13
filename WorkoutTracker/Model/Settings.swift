import Foundation

/// Design v7's Settings sheet, opened from the gear on a day. The choices are
/// kept in `UserDefaults` (read with `@AppStorage`), apart from the workout log.
enum SettingsKey {
    static let theme = "settings.theme"
    static let dayStep = "settings.dayStep"
    static let weightStep = "settings.weightStep"

    static let all = [theme, dayStep, weightStep]
}

/// The app's look. Blue is the original light palette, Dark its navy
/// counterpart (v8), Drip v7's dark purple and pink one, and Ember Drip's look
/// in warm orange (v9, in place of v8's Drip Alt). The raw values are the
/// prototype's names, which is what's stored.
enum AppTheme: String, CaseIterable, Identifiable {
    case blue = "Blue"
    case dark = "Dark"
    case drip = "Drip"
    case ember = "Ember"

    var id: String { rawValue }
    var name: String { rawValue }
    /// For accessibility identifiers: "ember".
    var key: String { rawValue.lowercased().replacingOccurrences(of: " ", with: "-") }

    /// v9 replaced v8's Drip Alt with Ember, so a saved Drip Alt becomes Ember
    /// rather than falling back to Blue.
    static func migrate(_ defaults: UserDefaults = .standard) {
        if defaults.string(forKey: SettingsKey.theme) == "Drip Alt" {
            defaults.set(AppTheme.ember.rawValue, forKey: SettingsKey.theme)
        }
    }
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
