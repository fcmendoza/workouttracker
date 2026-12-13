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
        // v8's four, in its order. The names are what's stored, so v7's choice
        // ("Blue" or "Drip") still reads.
        XCTAssertEqual(AppTheme.allCases.map(\.name), ["Blue", "Dark", "Drip", "Drip Alt"])
        XCTAssertEqual(AppTheme(rawValue: "Drip"), .drip)
        XCTAssertEqual(AppTheme.allCases.map(\.key), ["blue", "dark", "drip", "drip-alt"])
        XCTAssertEqual(AppTheme.allCases.map { Palette.of($0).colorScheme }, [.light, .dark, .dark, .dark])
        XCTAssertEqual(DayStep.allCases.map(\.label), ["Every day", "Workout days"])
    }

    /// Dark is v8's `TH_DARK`; Drip Alt is Drip on `DRIP_BG`, with its own bar.
    func testNewThemesPalettes() {
        let dark = Palette.dark
        XCTAssertEqual(dark.accent.hex, 0x4DA3F0)
        XCTAssertEqual(dark.surface.hex, 0x172638)
        XCTAssertEqual(dark.ink.hex, 0xE6EEF7)
        XCTAssertEqual(dark.screen.map(\.color.hex), [0x0E1826])
        XCTAssertTrue(dark.glows.isEmpty)

        let alt = Palette.dripAlt, drip = Palette.drip
        XCTAssertEqual(alt.accent.hex, drip.accent.hex)
        XCTAssertEqual(alt.surface.hex, drip.surface.hex)
        XCTAssertEqual(alt.screen.first?.color.hex, 0x43147C)
        XCTAssertEqual(alt.screen.last?.color.hex, 0x3C137B)
        XCTAssertEqual(alt.glows.count, 4)
        XCTAssertNotEqual(alt.tabBar.hex, drip.tabBar.hex)
        XCTAssertTrue(drip.glows.isEmpty)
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
