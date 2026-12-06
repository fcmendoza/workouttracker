import Foundation

/// The composer's reps and weight, before they're logged. Like the prototype's
/// `draft`, it isn't saved: it starts over each time the exercise is opened.
struct SetDraft: Equatable {
    var reps: String
    var lb: String

    /// The weight buttons' step, the prototype's `weightStep` default.
    static let weightStep = 5.0

    /// What the composer starts with: the last set logged this session, else the
    /// first set of the last session, else 6 reps (bodyweight) or 15 at the
    /// exercise's default weight.
    static func start(for entry: Entry, lastSession: Entry?) -> SetDraft {
        if let set = entry.sets.last ?? lastSession?.sets.first {
            return SetDraft(reps: set.reps, lb: set.lb)
        }
        let exercise = entry.exercise
        return SetDraft(reps: exercise.isBodyweight ? "6" : "15", lb: exercise.defaultWeight)
    }

    /// One rep up or down, never below 0. "6.5" goes to "7.5".
    mutating func stepReps(_ direction: Double) {
        reps = Self.step(reps, by: direction)
    }

    /// `weightStep` up or down, never below 0. For bodyweight exercises 0 added
    /// pounds is shown as empty, which reads "BW".
    mutating func stepWeight(_ direction: Double, bodyweight: Bool) {
        let value = Self.step(lb, by: direction * Self.weightStep)
        lb = bodyweight && value == "0" ? "" : value
    }

    /// A set needs some reps (the prototype's `if (!num(draft.reps)) return`).
    var canLog: Bool { Num.parse(reps) != 0 }

    private static func step(_ value: String, by delta: Double) -> String {
        Num.format(max(0, Num.parse(value) + delta))
    }
}
