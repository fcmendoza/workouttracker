import XCTest
@testable import WorkoutTracker

final class FormatTests: XCTestCase {
    func testParseReadsTheLeadingNumberLikeParseFloat() {
        XCTAssertEqual(Num.parse("6.3"), 6.3)
        XCTAssertEqual(Num.parse("12 reps"), 12)
        XCTAssertEqual(Num.parse(".5"), 0.5)
        XCTAssertEqual(Num.parse(" 7"), 7)
        XCTAssertEqual(Num.parse("6,5"), 6.5, "a comma decimal separator")
        XCTAssertEqual(Num.parse(""), 0)
        XCTAssertEqual(Num.parse("BW"), 0)
        XCTAssertEqual(Num.parse("inf"), 0)
    }

    func testFormatRoundsToOneDecimal() {
        XCTAssertEqual(Num.format(100), "100")
        XCTAssertEqual(Num.format(6.25), "6.3")
        XCTAssertEqual(Num.format(6.24), "6.2")
        XCTAssertEqual(Num.format(15.5), "15.5")
        XCTAssertEqual(Num.format(9830), "9830")
        XCTAssertEqual(Num.format(0), "0")
        XCTAssertEqual(Num.format(-0.5), "-0.5")
        XCTAssertEqual(Num.format(0.1 + 0.2), "0.3")
    }

    func testSetLabels() {
        XCTAssertEqual(Summary.set(WorkoutSet(reps: "6", lb: ""), of: .pullups), "6")
        XCTAssertEqual(Summary.set(WorkoutSet(reps: "6", lb: "10"), of: .pullups), "6+10")
        XCTAssertEqual(Summary.set(WorkoutSet(reps: "30", lb: "100"), of: .hipabd), "30×100")
        XCTAssertEqual(Summary.set(WorkoutSet(reps: "18", lb: "0"), of: .lateral), "18")
        XCTAssertEqual(Summary.set(WorkoutSet(reps: "", lb: "5"), of: .lateral), "0×5")
        XCTAssertEqual(Summary.set(WorkoutSet(reps: "6.3", lb: "2.50"), of: .dips), "6.3+2.5", "reps as typed, weight normalized")
    }

    func testEntryAndDaySummaries() {
        let pullups = Entry(id: "a", exercise: .pullups, sets: [
            WorkoutSet(reps: "6", lb: ""), WorkoutSet(reps: "6", lb: ""), WorkoutSet(reps: "5", lb: ""),
        ])
        let dips = Entry(id: "b", exercise: .dips, sets: [WorkoutSet(reps: "12.5", lb: "")])
        XCTAssertEqual(Summary.entry(pullups), "6 · 6 · 5")
        XCTAssertEqual(Summary.entry(Entry(id: "c", exercise: .dips, sets: [])), "No sets yet")
        XCTAssertEqual(Summary.counts(sets: 1, reps: 12.5), "1 set · 12.5 reps")
        XCTAssertEqual(Summary.day(WorkoutDay(date: "2026-11-30", entries: [pullups, dips])), "2 exercises · 4 sets · 29.5 reps")
        XCTAssertEqual(Summary.day(WorkoutDay(date: "2026-11-30", entries: [dips])), "1 exercise · 1 set · 12.5 reps")
    }

    func testDayKeys() {
        XCTAssertEqual(DayKey.weekday("2026-11-30"), 1, "Monday")
        XCTAssertEqual(DayKey.short("2026-11-29"), "Sun 11/29")
        XCTAssertEqual(DayKey.short("2026-09-22"), "Tue 9/22")
        XCTAssertEqual(DayKey.full("2026-11-30"), "11/30/2026")
        XCTAssertEqual(DayKey.weekdayLong[DayKey.weekday("2026-12-05")], "Saturday")

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Mexico_City")!
        let lateEvening = calendar.date(from: DateComponents(year: 2026, month: 3, day: 7, hour: 23, minute: 59))!
        XCTAssertEqual(DayKey.key(for: lateEvening, calendar: calendar), "2026-03-07")
    }
}
