import XCTest
@testable import WorkoutTracker

@MainActor
final class WorkoutStoreTests: XCTestCase {
    private let today = "2026-11-30"

    private func seeded() -> WorkoutStore {
        WorkoutStore(days: SeedData.days(), today: today)
    }

    func testSeedMatchesThePrototypeLog() {
        let days = SeedData.days()
        XCTAssertEqual(days.count, 23)
        XCTAssertEqual(days.first?.date, "2026-11-30")
        XCTAssertEqual(days.last?.date, "2026-09-22")
        XCTAssertEqual(days.reduce(0) { $0 + $1.entries.count }, 41)
        XCTAssertEqual(days.reduce(0) { $0 + $1.setCount }, 108)

        // v10 starts Mon 11/30 with Hip Thrust.
        XCTAssertEqual(days[0].entries.map(\.exercise), [.hipthrust])
        XCTAssertEqual(Summary.entry(days[0].entries[0]), "15×50 · 15×70 · 15×90")

        let nov29 = days[1]
        XCTAssertEqual(nov29.entries.map(\.exercise), [.pullups, .deltoid, .crunch], "entries in catalog order")
        XCTAssertEqual(Summary.entry(nov29.entries[2]), "22×40 · 22×45 · 20×45")
        XCTAssertEqual(nov29.entries[2].sets[1].note, "Dropped to 40 lb mid-set")

        // "No handle" sits on every set of that session.
        let nov08 = days.first { $0.date == "2026-11-08" }!
        let triceps = nov08.entries.first { $0.exercise == .triceps }!
        XCTAssertEqual(triceps.sets.map(\.note), ["No handle", "No handle"])
        // Shrugs default to 35 lb, except where the log says otherwise.
        let shrugs = nov08.entries.first { $0.exercise == .shrugs }!
        XCTAssertEqual(Summary.entry(shrugs), "20×25 · 16×35")
    }

    func testEmptyDaysAreNotKept() {
        let store = WorkoutStore(days: [], today: today)
        let id = store.addEntry(.dips, on: today)
        XCTAssertEqual(store.days.count, 1)
        store.removeEntry(id, on: today)
        XCTAssertTrue(store.days.isEmpty)

        store.setNote("Slept badly", on: today)
        XCTAssertEqual(store.days.map(\.date), [today], "a note alone keeps the day")
        store.setNote("", on: today)
        XCTAssertTrue(store.days.isEmpty)
    }

    func testAddingAnExerciseTwiceOpensTheFirst() {
        let store = WorkoutStore(days: [], today: today)
        let first = store.addEntry(.pullups, on: today)
        let second = store.addEntry(.pullups, on: today)
        XCTAssertEqual(first, second)
        XCTAssertEqual(store.day(today).entries.count, 1)
    }

    func testLoggingAndDeletingSets() {
        let store = WorkoutStore(days: [], today: today)
        let id = store.addEntry(.hipabd, on: today)
        let first = store.addSet(reps: "30", lb: "120", to: id, on: today)
        let second = store.addSet(reps: "28", lb: "130", to: id, on: today)
        XCTAssertNotEqual(first, second)
        XCTAssertEqual(store.entry(id, on: today).map(Summary.entry), "30×120 · 28×130")

        store.updateSet(first, in: id, on: today) { $0.note = "Mix" }
        XCTAssertEqual(store.entry(id, on: today)?.sets.map(\.note), ["Mix", ""])

        store.deleteSet(first, in: id, on: today)
        XCTAssertEqual(store.entry(id, on: today)?.sets.map(\.id), [second])
    }

    func testMovingEntries() {
        let store = WorkoutStore(days: [], today: today)
        let a = store.addEntry(.pullups, on: today)
        let b = store.addEntry(.dips, on: today)
        store.moveEntry(b, by: -1, on: today)
        XCTAssertEqual(store.day(today).entries.map(\.id), [b, a])
        store.moveEntry(b, by: -1, on: today)
        XCTAssertEqual(store.day(today).entries.map(\.id), [b, a], "already first")
    }

    func testLastSessionSkipsLaterDaysAndEmptyEntries() {
        let store = seeded()
        XCTAssertEqual(store.lastSession(of: .pullups, before: today)?.date, "2026-11-29")
        XCTAssertEqual(store.lastSession(of: .pullups, before: "2026-11-29")?.date, "2026-11-24")
        XCTAssertNil(store.lastSession(of: .crunch, before: "2026-11-29"))

        store.addEntry(.dips, on: today)
        XCTAssertEqual(store.lastSession(of: .dips, before: "2026-12-01")?.date, "2026-11-27", "today's dips have no sets yet")
    }

    func testSavesAndLoads() throws {
        let dir = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        let url = dir.appending(path: "workouts.json")
        defer { try? FileManager.default.removeItem(at: dir) }

        let store = WorkoutStore(days: SeedData.days(), today: today, fileURL: url)
        let id = store.addEntry(.dips, on: today)
        store.addSet(reps: "12", lb: "", to: id, on: today)
        store.setNote("Good energy", on: today)
        store.setNote("Seat on 4", forEntry: id, on: today)

        let loaded = try XCTUnwrap(WorkoutStore.load(url))
        XCTAssertEqual(loaded.count, 23, "today was already in the seed")
        XCTAssertEqual(loaded.first?.note, "Good energy")
        let dips = try XCTUnwrap(loaded.first?.entries.first { $0.id == id })
        XCTAssertEqual(dips.note, "Seat on 4")
        XCTAssertEqual(dips.sets.first?.id, store.entry(id, on: today)?.sets.first?.id)
    }

    /// A log saved before exercise notes existed (as on the phone) still loads.
    func testAFileWithoutExerciseNotesLoads() throws {
        let dir = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let url = dir.appending(path: "workouts.json")
        let old = """
        {"version": 1, "days": [{"date": "2026-12-08", "note": "With trainer", "entries": [
          {"id": "2026-12-08-pullups", "exercise": "pullups",
           "sets": [{"id": "6F1C2D1E-1111-4222-8333-944455556666", "reps": "6", "lb": "", "note": ""}]}
        ]}]}
        """
        try Data(old.utf8).write(to: url)

        let loaded = try XCTUnwrap(WorkoutStore.load(url))
        XCTAssertEqual(loaded.first?.entries.first?.note, "")
        XCTAssertEqual(loaded.first?.entries.first?.sets.first?.reps, "6")
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: dir.path()), ["workouts.json"])
    }

    func testAnUnreadableFileIsMovedAsideNotLost() throws {
        let dir = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let url = dir.appending(path: "workouts.json")
        try Data("not json".utf8).write(to: url)

        XCTAssertNil(WorkoutStore.load(url))
        let files = try FileManager.default.contentsOfDirectory(atPath: dir.path())
        XCTAssertEqual(files.count, 1)
        XCTAssertTrue(files[0].hasPrefix("workouts-unreadable-"), files[0])
    }

    /// An export (the saved file wrapped with extra keys) can be imported, and
    /// a bad one is left where it is.
    func testImportReadsAnExportAndLeavesBadFilesAlone() throws {
        let dir = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let export = dir.appending(path: "export.json")
        try Data("""
        {"exportedAt": "2026-12-31", "settings": {"theme": "Dark"}, "version": 1, "days": [
          {"date": "2026-12-29", "note": "", "entries": [{"id": "e1", "exercise": "dips", "note": "",
           "sets": [{"id": "6F1C2D1E-1111-4222-8333-944455556666", "reps": "10", "lb": "", "note": ""}]}]}]}
        """.utf8).write(to: export)
        let days = try XCTUnwrap(WorkoutStore.read(export))
        XCTAssertEqual(days.map(\.date), ["2026-12-29"])
        XCTAssertEqual(days.first?.entries.first?.exercise, .dips)

        let bad = dir.appending(path: "bad.json")
        try Data("not json".utf8).write(to: bad)
        XCTAssertNil(WorkoutStore.read(bad))
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: dir.path()).sorted(), ["bad.json", "export.json"])
    }

    func testDayButtonsEveryDayOrWorkoutDaysOnly() {
        let store = seeded()
        XCTAssertEqual(store.neighbor(of: "2026-11-29", by: -1, step: .everyDay), "2026-11-28")
        XCTAssertEqual(store.neighbor(of: "2026-11-29", by: 1, step: .everyDay), "2026-11-30")
        XCTAssertNil(store.neighbor(of: today, by: 1, step: .everyDay))

        // Workout days skip 11/28; today is always a stop, even with no workout.
        XCTAssertEqual(store.neighbor(of: "2026-11-29", by: -1, step: .workoutDays), "2026-11-27")
        XCTAssertEqual(store.neighbor(of: "2026-11-27", by: 1, step: .workoutDays), "2026-11-29")
        XCTAssertEqual(store.neighbor(of: "2026-11-29", by: 1, step: .workoutDays), today)
        XCTAssertEqual(store.neighbor(of: today, by: -1, step: .workoutDays), "2026-11-29")
        XCTAssertNil(store.neighbor(of: today, by: 1, step: .workoutDays))
        // From a day with no workout, the nearest one either side.
        XCTAssertEqual(store.neighbor(of: "2026-11-28", by: -1, step: .workoutDays), "2026-11-27")
        XCTAssertEqual(store.neighbor(of: "2026-11-28", by: 1, step: .workoutDays), "2026-11-29")
        // Nothing before the first workout.
        XCTAssertNil(store.neighbor(of: "2026-09-22", by: -1, step: .workoutDays))
        XCTAssertEqual(store.neighbor(of: "2026-09-22", by: -1, step: .everyDay), "2026-09-21")

        // A day with only a note isn't a workout day.
        store.setNote("Rest day", on: "2026-11-28")
        XCTAssertEqual(store.neighbor(of: "2026-11-29", by: -1, step: .workoutDays), "2026-11-27")
    }

    func testTodayMovesOnUnlessPinned() {
        let store = WorkoutStore(days: [], today: "2026-11-30")
        store.refreshToday(now: Date())
        XCTAssertEqual(store.today, DayKey.key(for: Date()))

        let pinned = WorkoutStore(days: [], today: "2026-11-30", fixedToday: true)
        pinned.refreshToday(now: Date())
        XCTAssertEqual(pinned.today, "2026-11-30")
    }
}
