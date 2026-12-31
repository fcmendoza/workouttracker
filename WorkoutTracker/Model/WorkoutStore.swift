import Foundation
import Observation

/// All workout data, and every change made to it. Each change is saved to a
/// JSON file straight away (the whole log is a few kilobytes).
@MainActor
@Observable
final class WorkoutStore {
    /// Newest first. Days with no exercises and no note are left out.
    private(set) var days: [WorkoutDay]

    /// Today's day key. Kept current by `refreshToday()`.
    private(set) var today: String

    @ObservationIgnored private let fileURL: URL?
    @ObservationIgnored private let fixedToday: Bool

    init(days: [WorkoutDay], today: String, fileURL: URL? = nil, fixedToday: Bool = false) {
        self.days = days.filter { !$0.isEmpty }.sorted { $0.date > $1.date }
        self.today = today
        self.fileURL = fileURL
        self.fixedToday = fixedToday
    }

    /// The app's store: the saved log, or the seed on first launch.
    ///
    /// UI tests set `WORKOUTTRACKER_TODAY` to pin the date, and
    /// `WORKOUTTRACKER_RESET=1` to start again from the seed (and default settings).
    /// `WORKOUTTRACKER_IMPORT` names a log file to start from in place of the
    /// seed: the manual's screenshots use a copy of the log from the phone.
    static func live(environment: [String: String] = ProcessInfo.processInfo.environment) -> WorkoutStore {
        let url = URL.applicationSupportDirectory.appending(path: "workouts.json")
        if environment["WORKOUTTRACKER_RESET"] == "1" {
            try? FileManager.default.removeItem(at: url)
            for key in SettingsKey.all { UserDefaults.standard.removeObject(forKey: key) }
        }
        let pinned = environment["WORKOUTTRACKER_TODAY"]
        let imported = environment["WORKOUTTRACKER_IMPORT"].flatMap { read(URL(fileURLWithPath: $0)) }
        return WorkoutStore(
            days: imported ?? load(url) ?? SeedData.days(),
            today: pinned ?? DayKey.key(for: Date()),
            fileURL: url,
            fixedToday: pinned != nil
        )
    }

    /// Moves Today on after midnight.
    func refreshToday(now: Date = Date()) {
        guard !fixedToday else { return }
        let key = DayKey.key(for: now)
        if key != today { today = key }
    }

    // MARK: Reading

    func day(_ date: String) -> WorkoutDay {
        days.first { $0.date == date } ?? WorkoutDay(date: date)
    }

    func entry(_ id: String, on date: String) -> Entry? {
        day(date).entries.first { $0.id == id }
    }

    /// Days with at least one exercise, newest first.
    var loggedDays: [WorkoutDay] { days.filter { !$0.entries.isEmpty } }

    /// The day ‹ (`offset` -1) or › (+1) goes to from `date`, or nil if there's
    /// none: never past today. With `.workoutDays` it's the nearest day with a
    /// workout, or today (the prototype's "Logged days only").
    func neighbor(of date: String, by offset: Int, step: DayStep) -> String? {
        switch step {
        case .everyDay:
            return DayKey.neighbor(of: date, by: offset, today: today)
        case .workoutDays:
            let stops = Set(loggedDays.map(\.date)).union([today]).sorted()
            return offset > 0 ? stops.first { $0 > date } : stops.last { $0 < date }
        }
    }

    /// The most recent day before `date` on which `exercise` has sets.
    func lastSession(of exercise: Exercise, before date: String) -> (date: String, entry: Entry)? {
        for day in days where day.date < date {
            if let entry = day.entries.first(where: { $0.exercise == exercise && !$0.sets.isEmpty }) {
                return (day.date, entry)
            }
        }
        return nil
    }

    // MARK: Changing

    func updateDay(_ date: String, _ change: (inout WorkoutDay) -> Void) {
        var all = days
        if let i = all.firstIndex(where: { $0.date == date }) {
            change(&all[i])
        } else {
            var day = WorkoutDay(date: date)
            change(&day)
            all.append(day)
        }
        days = all.filter { !$0.isEmpty }.sorted { $0.date > $1.date }
        save()
    }

    func updateEntry(_ id: String, on date: String, _ change: (inout Entry) -> Void) {
        updateDay(date) { day in
            if let i = day.entries.firstIndex(where: { $0.id == id }) { change(&day.entries[i]) }
        }
    }

    func setNote(_ note: String, on date: String) {
        updateDay(date) { $0.note = note }
    }

    func setNote(_ note: String, forEntry id: String, on date: String) {
        updateEntry(id, on: date) { $0.note = note }
    }

    /// Adds `exercise` to the day, unless it's there already. Returns its entry ID either way.
    @discardableResult
    func addEntry(_ exercise: Exercise, on date: String) -> String {
        if let existing = day(date).entries.first(where: { $0.exercise == exercise }) {
            return existing.id
        }
        let id = "\(date)-\(UUID().uuidString)"
        updateDay(date) { $0.entries.append(Entry(id: id, exercise: exercise, sets: [])) }
        return id
    }

    func removeEntry(_ id: String, on date: String) {
        updateDay(date) { $0.entries.removeAll { $0.id == id } }
    }

    /// Swaps the entry with its neighbour above (-1) or below (+1).
    func moveEntry(_ id: String, by offset: Int, on date: String) {
        updateDay(date) { day in
            guard let i = day.entries.firstIndex(where: { $0.id == id }),
                  day.entries.indices.contains(i + offset) else { return }
            day.entries.swapAt(i, i + offset)
        }
    }

    /// Logs a set at the end of the entry, and returns its ID.
    @discardableResult
    func addSet(reps: String, lb: String, to id: String, on date: String) -> UUID {
        let set = WorkoutSet(reps: reps, lb: lb)
        updateEntry(id, on: date) { $0.sets.append(set) }
        return set.id
    }

    func updateSet(_ setID: UUID, in id: String, on date: String, _ change: (inout WorkoutSet) -> Void) {
        updateEntry(id, on: date) { entry in
            if let i = entry.sets.firstIndex(where: { $0.id == setID }) { change(&entry.sets[i]) }
        }
    }

    func deleteSet(_ setID: UUID, in id: String, on date: String) {
        updateEntry(id, on: date) { $0.sets.removeAll { $0.id == setID } }
    }

    // MARK: Storage

    private func save() {
        guard let fileURL else { return }
        do {
            let data = try JSONEncoder().encode(WorkoutLog(version: 1, days: days))
            try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            print("WorkoutStore: couldn't save: \(error)")
        }
    }

    /// The saved days, or nil when there's no file yet. A file that can't be
    /// read is moved aside rather than overwritten, so nothing is lost.
    static func load(_ url: URL) -> [WorkoutDay]? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        do {
            return try JSONDecoder().decode(WorkoutLog.self, from: data).days
        } catch {
            let stamp = Int(Date().timeIntervalSince1970)
            let aside = url.deletingLastPathComponent().appending(path: "workouts-unreadable-\(stamp).json")
            try? FileManager.default.moveItem(at: url, to: aside)
            print("WorkoutStore: couldn't read \(url.lastPathComponent), moved it to \(aside.lastPathComponent): \(error)")
            return nil
        }
    }

    /// The days in a log file the app doesn't own, which is left as it is.
    /// Anything decodable as a `WorkoutLog` works, so an export that wraps
    /// the saved file with extra keys can be read too.
    static func read(_ url: URL) -> [WorkoutDay]? {
        do {
            return try JSONDecoder().decode(WorkoutLog.self, from: Data(contentsOf: url)).days
        } catch {
            print("WorkoutStore: couldn't import \(url.path): \(error)")
            return nil
        }
    }
}

/// The user's log from 9/22 to 11/29/2026, generated from the prototype by
/// `scripts/make-seed.sh`.
enum SeedData {
    static func days(bundle: Bundle = .main) -> [WorkoutDay] {
        guard let url = bundle.url(forResource: "SeedWorkouts", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let log = try? JSONDecoder().decode(WorkoutLog.self, from: data) else { return [] }
        return log.days
    }
}
