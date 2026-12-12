import XCTest
@testable import WorkoutTracker

/// Where ‹ › on a workout day go: every day, never past today.
final class DayNeighborTests: XCTestCase {
    func testStepsOneDayEitherWay() {
        XCTAssertEqual(DayKey.neighbor(of: "2026-11-29", by: -1, today: "2026-11-30"), "2026-11-28")
        XCTAssertEqual(DayKey.neighbor(of: "2026-11-29", by: 1, today: "2026-11-30"), "2026-11-30")
    }

    func testStopsAtToday() {
        XCTAssertNil(DayKey.neighbor(of: "2026-11-30", by: 1, today: "2026-11-30"))
    }

    func testCrossesMonthsYearsAndLeapDays() {
        XCTAssertEqual(DayKey.neighbor(of: "2026-12-01", by: -1, today: "2027-06-01"), "2026-11-30")
        XCTAssertEqual(DayKey.neighbor(of: "2026-12-31", by: 1, today: "2027-06-01"), "2027-01-01")
        XCTAssertEqual(DayKey.neighbor(of: "2028-03-01", by: -1, today: "2029-01-01"), "2028-02-29")
    }

    func testIgnoresDaylightSaving() {
        // US clocks change on 2026-03-08 and 2026-11-01.
        XCTAssertEqual(DayKey.neighbor(of: "2026-03-09", by: -1, today: "2026-12-31"), "2026-03-08")
        XCTAssertEqual(DayKey.neighbor(of: "2026-11-01", by: 1, today: "2026-12-31"), "2026-11-02")
    }
}
