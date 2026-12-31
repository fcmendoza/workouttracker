import Foundation

/// One set. Reps and weight are kept exactly as typed ("6.3", "", "45"), so a
/// half-typed value survives a relaunch; `Num.parse` reads them when adding up.
struct WorkoutSet: Codable, Hashable, Identifiable {
    var id: UUID
    var reps: String
    /// Pounds. Empty means none, which for bodyweight exercises means just bodyweight.
    var lb: String
    var note: String

    init(id: UUID = UUID(), reps: String, lb: String, note: String = "") {
        self.id = id
        self.reps = reps
        self.lb = lb
        self.note = note
    }

    private enum CodingKeys: String, CodingKey { case id, reps, lb, note }

    /// The bundled seed has no set IDs, and every field is optional so a
    /// hand-edited file still loads.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        reps = try c.decodeIfPresent(String.self, forKey: .reps) ?? ""
        lb = try c.decodeIfPresent(String.self, forKey: .lb) ?? ""
        note = try c.decodeIfPresent(String.self, forKey: .note) ?? ""
    }
}

/// One exercise within a day.
struct Entry: Codable, Hashable, Identifiable {
    var id: String
    var exercise: Exercise
    var sets: [WorkoutSet]
    /// Form cues, machine settings, how it felt (design v5).
    var note: String

    /// The note as it's quoted on the day's card and in the next session's
    /// banner, without the spaces and blank lines typed after it.
    var quotedNote: String { note.trimmingCharacters(in: .whitespacesAndNewlines) }

    init(id: String, exercise: Exercise, sets: [WorkoutSet], note: String = "") {
        self.id = id
        self.exercise = exercise
        self.sets = sets
        self.note = note
    }

    private enum CodingKeys: String, CodingKey { case id, exercise, sets, note }

    /// Files saved before v5 have no `note`; they must still load.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        exercise = try c.decode(Exercise.self, forKey: .exercise)
        sets = try c.decodeIfPresent([WorkoutSet].self, forKey: .sets) ?? []
        note = try c.decodeIfPresent(String.self, forKey: .note) ?? ""
    }

    var totalReps: Double { sets.reduce(0) { $0 + Num.parse($1.reps) } }
}

/// A workout day, keyed by its local date ("2026-11-29").
struct WorkoutDay: Codable, Hashable, Identifiable {
    var date: String
    var note: String
    var entries: [Entry]

    var id: String { date }

    init(date: String, note: String = "", entries: [Entry] = []) {
        self.date = date
        self.note = note
        self.entries = entries
    }

    private enum CodingKeys: String, CodingKey { case date, note, entries }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        date = try c.decode(String.self, forKey: .date)
        note = try c.decodeIfPresent(String.self, forKey: .note) ?? ""
        entries = try c.decodeIfPresent([Entry].self, forKey: .entries) ?? []
    }

    var setCount: Int { entries.reduce(0) { $0 + $1.sets.count } }
    var totalReps: Double { entries.reduce(0) { $0 + $1.totalReps } }

    /// Days with no exercises and no note aren't stored.
    var isEmpty: Bool { entries.isEmpty && note.isEmpty }
}

/// The file format, for both the saved log and the bundled seed.
struct WorkoutLog: Codable {
    var version: Int
    var days: [WorkoutDay]
}
