import XCTest
@testable import WorkoutTracker

/// The date picker's months, matching the prototype's calendar grid.
final class CalendarMonthTests: XCTestCase {
    func testNovember2026StartsOnSunday() {
        let november = CalendarMonth(containing: "2026-11-29")
        XCTAssertEqual(november.title, "November 2026")
        XCTAssertEqual(november.leadingBlanks, 0)
        XCTAssertEqual(november.days.count, 30)
        XCTAssertEqual(november.days.first, "2026-11-01")
        XCTAssertEqual(november.days.last, "2026-11-30")
    }

    func testDecember2026StartsOnTuesday() {
        let december = CalendarMonth(containing: "2026-12-05")
        XCTAssertEqual(december.leadingBlanks, 2)
        XCTAssertEqual(december.days.count, 31)
    }

    func testLeapFebruary() {
        XCTAssertEqual(CalendarMonth(year: 2028, month: 2).days.count, 29)
        XCTAssertEqual(CalendarMonth(year: 2027, month: 2).days.count, 28)
    }

    func testShiftingAcrossYears() {
        let january = CalendarMonth(year: 2027, month: 1)
        XCTAssertEqual(january.shifted(by: -1), CalendarMonth(year: 2026, month: 12))
        XCTAssertEqual(CalendarMonth(year: 2026, month: 12).shifted(by: 1), january)
        XCTAssertEqual(january.shifted(by: -13), CalendarMonth(year: 2025, month: 12))
    }

    func testEveryMonthFitsSixRows() {
        var month = CalendarMonth(year: 2026, month: 1)
        for _ in 0..<48 {
            XCTAssertLessThanOrEqual(month.leadingBlanks + month.days.count, 42, month.title)
            month = month.shifted(by: 1)
        }
    }
}
