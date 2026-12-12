import Foundation

/// Number parsing and formatting, matching the prototype's `num` and `fn`.
enum Num {
    /// Reads the leading number of a typed value, like JavaScript's
    /// `parseFloat(v) || 0`: "6.3" is 6.3, "12 reps" is 12, "" is 0. A comma is
    /// read as a decimal point, for keyboards that offer one.
    static func parse(_ text: String) -> Double {
        let normalized = text.replacingOccurrences(of: ",", with: ".")
        let scanner = Scanner(string: normalized)
        scanner.charactersToBeSkipped = .whitespaces
        guard let value = scanner.scanDouble(), value.isFinite else { return 0 }
        return value
    }

    /// Rounds to one decimal and drops a trailing ".0": 6.25 is "6.3", 100 is "100".
    static func format(_ value: Double) -> String {
        let rounded = (value * 10 + 0.5).rounded(.down) / 10  // Math.round(n * 10) / 10
        if rounded == rounded.rounded(), abs(rounded) < 1e15 {
            return String(Int64(rounded))
        }
        return String(format: "%.1f", rounded)
    }
}

/// The one-line descriptions of sets and exercises used across the app.
enum Summary {
    /// "6", "6+10" (bodyweight plus 10 lb), "30×100".
    static func set(_ set: WorkoutSet, of exercise: Exercise) -> String {
        let reps = set.reps.isEmpty ? "0" : set.reps
        let lb = Num.parse(set.lb)
        guard lb != 0 else { return reps }
        return reps + (exercise.isBodyweight ? "+" : "×") + Num.format(lb)
    }

    /// "6 · 6 · 5", or "No sets yet".
    static func entry(_ entry: Entry) -> String {
        guard !entry.sets.isEmpty else { return "No sets yet" }
        return entry.sets.map { set($0, of: entry.exercise) }.joined(separator: " · ")
    }

    /// A set card's weight: "BW", "BW + 10 lb", "100 lb", or "—" for none.
    static func weight(_ set: WorkoutSet, of exercise: Exercise) -> String {
        let lb = Num.parse(set.lb)
        if exercise.isBodyweight { return lb == 0 ? "BW" : "BW + \(Num.format(lb)) lb" }
        return lb == 0 ? "—" : "\(Num.format(lb)) lb"
    }

    /// `weight` for VoiceOver, which reads "BW" as letters.
    static func spokenWeight(_ set: WorkoutSet, of exercise: Exercise) -> String {
        let lb = Num.parse(set.lb)
        if exercise.isBodyweight { return lb == 0 ? "bodyweight" : "bodyweight plus \(Num.format(lb)) pounds" }
        return lb == 0 ? "no weight" : "\(Num.format(lb)) pounds"
    }

    /// "3 sets · 17 reps", "1 set · 6 reps".
    static func counts(sets: Int, reps: Double) -> String {
        "\(sets) \(sets == 1 ? "set" : "sets") · \(Num.format(reps)) reps"
    }

    /// "2 exercises · 6 sets · 52 reps".
    static func day(_ day: WorkoutDay) -> String {
        let n = day.entries.count
        return "\(n) \(n == 1 ? "exercise" : "exercises") · " + counts(sets: day.setCount, reps: day.totalReps)
    }
}

/// Day keys are local calendar dates written "yyyy-MM-dd", so they sort as
/// strings and don't shift with time zones. The app's text is English, so the
/// names and the m/d order are fixed rather than localized.
enum DayKey {
    static let weekdayShort = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    static let weekdayLong = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
    static let monthLong = ["January", "February", "March", "April", "May", "June",
                            "July", "August", "September", "October", "November", "December"]

    static func key(for date: Date, calendar: Calendar = .current) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    static func key(year: Int, month: Int, day: Int) -> String {
        String(format: "%04d-%02d-%02d", year, month, day)
    }

    static func parts(_ key: String) -> (year: Int, month: Int, day: Int) {
        let p = key.split(separator: "-").compactMap { Int($0) }
        guard p.count == 3 else { return (1970, 1, 1) }
        return (p[0], p[1], p[2])
    }

    /// 0 is Sunday.
    static func weekday(_ key: String) -> Int {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let p = parts(key)
        let date = calendar.date(from: DateComponents(year: p.year, month: p.month, day: p.day)) ?? .distantPast
        return calendar.component(.weekday, from: date) - 1
    }

    /// "11/29"
    static func monthDay(_ key: String) -> String {
        let p = parts(key)
        return "\(p.month)/\(p.day)"
    }

    /// "Sun 11/29"
    static func short(_ key: String) -> String {
        "\(weekdayShort[weekday(key)]) \(monthDay(key))"
    }

    /// "11/29/2026"
    static func full(_ key: String) -> String {
        "\(monthDay(key))/\(parts(key).year)"
    }

    /// The day before (-1) or after (+1), or nil past `today`. Where ‹ and ›
    /// on a workout day go.
    static func neighbor(of key: String, by offset: Int, today: String) -> String? {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let p = parts(key)
        guard let date = calendar.date(from: DateComponents(year: p.year, month: p.month, day: p.day)),
              let moved = calendar.date(byAdding: .day, value: offset, to: date) else { return nil }
        let next = self.key(for: moved, calendar: calendar)
        return next > today ? nil : next
    }
}

/// One month of the date picker's calendar. Worked out in UTC, like `DayKey.weekday`.
struct CalendarMonth: Equatable {
    var year: Int
    /// 1 is January.
    var month: Int

    init(year: Int, month: Int) {
        self.year = year
        self.month = month
    }

    init(containing key: String) {
        let p = DayKey.parts(key)
        self.init(year: p.year, month: p.month)
    }

    /// "December 2026"
    var title: String { "\(DayKey.monthLong[month - 1]) \(year)" }

    /// Blank cells before the 1st, in a week that starts on Sunday.
    var leadingBlanks: Int { DayKey.weekday(DayKey.key(year: year, month: month, day: 1)) }

    /// The month's day keys, in order.
    var days: [String] {
        let count = Self.calendar.range(of: .day, in: .month, for: firstDate)?.count ?? 30
        return (1...count).map { DayKey.key(year: year, month: month, day: $0) }
    }

    func shifted(by months: Int) -> CalendarMonth {
        let index = year * 12 + (month - 1) + months
        return CalendarMonth(year: index / 12, month: index % 12 + 1)
    }

    private var firstDate: Date {
        Self.calendar.date(from: DateComponents(year: year, month: month, day: 1)) ?? .distantPast
    }

    private static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()
}
