import XCTest
@testable import WorkoutTracker

@MainActor
final class SettingsTests: XCTestCase {
    func testWeightStepGoesInOnesToFiveThenFives() {
        var up = [1]
        while up.last! < 25 { up.append(WeightStep.larger(than: up.last!)) }
        XCTAssertEqual(up, [1, 2, 3, 4, 5, 10, 15, 20, 25])
        XCTAssertEqual(WeightStep.larger(than: 25), 25)

        var down = [25]
        while down.last! > 1 { down.append(WeightStep.smaller(than: down.last!)) }
        XCTAssertEqual(down, [25, 20, 15, 10, 5, 4, 3, 2, 1])
        XCTAssertEqual(WeightStep.smaller(than: 1), 1)

        XCTAssertEqual(WeightStep.clamped(0), 1)
        XCTAssertEqual(WeightStep.clamped(40), 25)
        XCTAssertEqual(WeightStep.standard, 5)
    }

    func testThemesAndDayStepLabels() {
        XCTAssertEqual(AppTheme.allCases.map(\.name), ["Blue", "Drip"])
        XCTAssertEqual(Theme.colorScheme(for: .blue), .light)
        XCTAssertEqual(Theme.colorScheme(for: .drip), .dark)
        XCTAssertEqual(DayStep.allCases.map(\.label), ["Every day", "Workout days"])
    }

    /// v7's `ORDER`, and its new name for the lateral raise.
    func testExerciseOrderAndNames() {
        XCTAssertEqual(
            Exercise.allCases.map(\.rawValue),
            ["pullups", "squats", "hipabd", "dips", "lateral", "deltoid", "triceps", "shrugs", "crunch"]
        )
        XCTAssertEqual(Exercise.lateral.name, "Lateral Raise")
        XCTAssertEqual(Exercise.lateral.shortName, "Lateral raise")
    }
}
