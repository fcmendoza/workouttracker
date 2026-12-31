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
        // v9's four, in its order. The names are what's stored, so v7's choice
        // ("Blue" or "Drip") still reads.
        XCTAssertEqual(AppTheme.allCases.map(\.name), ["Blue", "Dark", "Drip", "Ember"])
        XCTAssertEqual(AppTheme(rawValue: "Drip"), .drip)
        XCTAssertEqual(AppTheme.allCases.map(\.key), ["blue", "dark", "drip", "ember"])
        XCTAssertEqual(AppTheme.allCases.map { Palette.of($0).colorScheme }, [.light, .dark, .dark, .dark])
        XCTAssertEqual(DayStep.allCases.map(\.label), ["Every day", "Workout days"])
    }

    /// Dark is v8's `TH_DARK`, Ember v9's `TH_EMBER`.
    func testNewThemesPalettes() {
        let dark = Palette.dark
        XCTAssertEqual(dark.accent.hex, 0x4DA3F0)
        XCTAssertEqual(dark.surface.hex, 0x172638)
        XCTAssertEqual(dark.ink.hex, 0xE6EEF7)
        XCTAssertEqual(dark.screen.map(\.color.hex), [0x0E1826])

        let ember = Palette.ember
        XCTAssertEqual(ember.accent.hex, 0xD97757)
        XCTAssertEqual(ember.surface.hex, 0x2A2420)
        XCTAssertEqual(ember.ink.hex, 0xF5ECE4)
        XCTAssertEqual(ember.accentSoft.hex, 0x4A3027)
        XCTAssertEqual(ember.accentSoft.alpha, 1)
        XCTAssertEqual(ember.screen.map(\.color.hex), [0x1C1815, 0x221A16, 0x3A2219])
        XCTAssertEqual(ember.screen.map(\.location), [0, 0.55, 1])
    }

    /// A Drip Alt saved by v8 becomes Ember; anything else is left alone.
    func testDripAltBecomesEmber() throws {
        let name = "SettingsTests.migrate"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }

        defaults.set("Drip Alt", forKey: SettingsKey.theme)
        AppTheme.migrate(defaults)
        XCTAssertEqual(defaults.string(forKey: SettingsKey.theme), "Ember")

        defaults.set("Drip", forKey: SettingsKey.theme)
        AppTheme.migrate(defaults)
        XCTAssertEqual(defaults.string(forKey: SettingsKey.theme), "Drip")

        defaults.removeObject(forKey: SettingsKey.theme)
        AppTheme.migrate(defaults)
        XCTAssertNil(defaults.string(forKey: SettingsKey.theme))
    }

    /// The prototype's `ORDER` (v10 added Hip Thrust before the crunch), v7's
    /// new name for the lateral raise and v10's for the crunch's chip.
    func testExerciseOrderAndNames() {
        XCTAssertEqual(
            Exercise.allCases.map(\.rawValue),
            ["pullups", "squats", "hipabd", "dips", "lateral", "deltoid", "triceps", "shrugs", "hipthrust", "crunch"]
        )
        XCTAssertEqual(Exercise.lateral.name, "Lateral Raise")
        XCTAssertEqual(Exercise.lateral.shortName, "Lateral raise")
        XCTAssertEqual(Exercise.crunch.name, "Hip Abduction Crunch")
        XCTAssertEqual(Exercise.crunch.shortName, "HA Crunch")
        XCTAssertEqual(Exercise.hipthrust.name, "Hip Thrust")
        XCTAssertEqual(Exercise.hipthrust.shortName, "Hip thrust")
        XCTAssertEqual(Exercise.hipthrust.tag, "Machine")
        XCTAssertFalse(Exercise.hipthrust.isBodyweight)
        XCTAssertEqual(Exercise.hipthrust.defaultReps, "15")
        XCTAssertEqual(Exercise.hipthrust.defaultWeight, "50")
    }
}
