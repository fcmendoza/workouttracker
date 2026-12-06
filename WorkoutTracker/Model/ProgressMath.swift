import Foundation

/// What the Progress chart plots for each session.
enum Metric: String, CaseIterable, Identifiable {
    /// The most reps in one set.
    case best
    /// All reps added up.
    case total
    /// Reps × lb, added up over the sets. Weighted exercises only.
    case volume

    var id: String { rawValue }

    var tabLabel: String {
        switch self {
        case .best: "Best set"
        case .total: "Total"
        case .volume: "Volume"
        }
    }

    var title: String {
        switch self {
        case .best: "Best set"
        case .total: "Total reps"
        case .volume: "Volume (reps × lb)"
        }
    }

    var unit: String { self == .volume ? " lb" : " reps" }

    static func available(for exercise: Exercise) -> [Metric] {
        exercise.isBodyweight ? [.best, .total] : allCases
    }

    /// Volume falls back to Best set for bodyweight exercises.
    func resolved(for exercise: Exercise) -> Metric {
        exercise.isBodyweight && self == .volume ? .best : self
    }
}

/// One day's sets of one exercise, as plotted.
struct Session: Identifiable, Equatable {
    let date: String
    let entry: Entry
    let best: Double
    let total: Double
    let volume: Double

    var id: String { date }

    init(date: String, entry: Entry) {
        self.date = date
        self.entry = entry
        let reps = entry.sets.map { Num.parse($0.reps) }
        best = reps.max() ?? 0
        total = reps.reduce(0, +)
        volume = entry.sets.reduce(0) { $0 + Num.parse($1.reps) * Num.parse($1.lb) }
    }

    func value(_ metric: Metric) -> Double {
        switch metric {
        case .best: best
        case .total: total
        case .volume: volume
        }
    }
}

/// The chart's arithmetic, kept apart from the view so it can be tested.
enum ProgressMath {
    /// Every day with sets of `exercise`, oldest first.
    static func sessions(of exercise: Exercise, in days: [WorkoutDay]) -> [Session] {
        days.sorted { $0.date < $1.date }.compactMap { day in
            day.entries.first { $0.exercise == exercise && !$0.sets.isEmpty }.map { Session(date: day.date, entry: $0) }
        }
    }

    /// The top of the y axis: 15% headroom, rounded up to a step that suits the
    /// size of the numbers, and never below 4.
    static func axisMax(_ values: [Double]) -> Double {
        let raw = max(values.max() ?? 0, 0) * 1.15
        let step: Double = raw > 2000 ? 1000 : raw > 200 ? 100 : raw > 40 ? 10 : 2
        return max(4, (raw / step).rounded(.up) * step)
    }

    /// Which sessions get a date under the x axis: the first, the last, and
    /// about six in all, skipping any that would crowd the last one.
    static func labeledIndices(count: Int) -> Set<Int> {
        guard count > 0 else { return [] }
        let every = Int((Double(count) / 6).rounded(.up))
        let clearance = Double(every) / 2 + 0.5
        return Set((0..<count).filter { (i: Int) -> Bool in
            if i == 0 || i == count - 1 { return true }
            let roomBeforeLast = Double(count - 1 - i)
            return i % every == 0 && roomBeforeLast >= clearance
        })
    }

    /// "+0.5 reps since Sat 10/25", or "First session". `isUp` picks green or red.
    static func delta(_ sessions: [Session], _ metric: Metric) -> (text: String, isUp: Bool) {
        guard let first = sessions.first, let last = sessions.last, sessions.count > 1 else {
            return ("First session", true)
        }
        let change = last.value(metric) - first.value(metric)
        let sign = change >= 0 ? "+" : "\u{2212}"
        return (sign + Num.format(abs(change)) + metric.unit + " since " + DayKey.short(first.date), change >= 0)
    }
}
