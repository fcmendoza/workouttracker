import XCTest

/// Drives the app through each screen and attaches a screenshot of it.
/// Export them with `xcrun xcresulttool export attachments` (see ../CLAUDE.md).
///
/// Every test starts from the seed log with Today pinned to Mon 11/30/2026,
/// the day after the last seeded workout, as in the prototype.
final class WorkoutTrackerUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    private func launch(reset: Bool = true) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchEnvironment["WORKOUTTRACKER_TODAY"] = "2026-11-30"
        if reset { app.launchEnvironment["WORKOUTTRACKER_RESET"] = "1" }
        app.launch()
        return app
    }

    private func screenshot(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name + "-iphonexsmax-ios18"
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    /// Replaces a field's text. Taps near its right edge so the caret lands
    /// after any text, even in the composer's centred fields.
    private func type(_ text: String, into field: XCUIElement) {
        field.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)).tap()
        if let current = field.value as? String, !current.isEmpty, current != field.placeholderValue {
            field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: current.count))
        }
        field.typeText(text)
    }

    private func waitForLabel(of element: XCUIElement, containing text: String) {
        let found = expectation(for: NSPredicate(format: "label CONTAINS %@", text), evaluatedWith: element)
        wait(for: [found], timeout: 3)
    }

    func testLoggingToday() {
        let app = launch()
        XCTAssertTrue(app.staticTexts["No exercises yet"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["edit-button"].exists)
        screenshot("today-empty")

        app.buttons["add-exercise"].tap()
        let pullups = app.buttons["add-option-pullups"]
        XCTAssertTrue(pullups.waitForExistence(timeout: 3))
        XCTAssertTrue(pullups.label.contains("Last: Sun 11/29 — 6 · 6 · 5"), pullups.label)
        sleep(1)
        screenshot("add-exercise-sheet")

        pullups.tap()
        let totals = app.staticTexts["exercise-totals"]
        XCTAssertTrue(totals.waitForExistence(timeout: 3))
        XCTAssertEqual(totals.label, "No sets yet")
        XCTAssertTrue(app.staticTexts["No sets yet. Log your first one below."].exists)
        XCTAssertTrue(app.otherElements["last-session"].exists || app.staticTexts["Last · Sun 11/29"].exists)

        // The composer starts from the first set last time (6, bodyweight).
        let reps = app.textFields["draft-reps"]
        let lb = app.textFields["draft-lb"]
        let log = app.buttons["log-set"]
        XCTAssertEqual(reps.value as? String, "6")
        XCTAssertEqual(lb.placeholderValue, "BW")
        XCTAssertEqual(log.label, "Log set 1")
        screenshot("exercise-empty")

        type("6.5", into: reps)
        XCTAssertTrue(app.toolbars.buttons["Done"].waitForExistence(timeout: 2))
        sleep(1)
        screenshot("exercise-composer-keyboard")
        log.tap()
        XCTAssertTrue(app.buttons["set-1"].waitForExistence(timeout: 3))
        XCTAssertEqual(app.buttons["set-1"].label, "Set 1: 6.5 reps, bodyweight")
        XCTAssertEqual(log.label, "Log set 2")
        XCTAssertEqual(reps.value as? String, "6.5", "the composer keeps what was logged")

        app.buttons["draft-reps-minus"].tap()
        XCTAssertEqual(reps.value as? String, "5.5")
        log.tap()

        app.buttons["draft-reps-minus"].tap()
        for _ in 0..<3 { app.buttons["draft-lb-plus"].tap() }
        XCTAssertEqual(lb.value as? String, "15")
        app.buttons["draft-lb-minus"].tap()
        log.tap()
        XCTAssertEqual(app.buttons["set-3"].label, "Set 3: 4.5 reps, bodyweight plus 10 pounds")
        XCTAssertEqual(totals.label, "3 sets · 16.5 reps")
        sleep(1)
        screenshot("exercise-composer")

        app.buttons["set-3"].tap()
        let note = app.textFields["sheet-note"]
        XCTAssertTrue(note.waitForExistence(timeout: 3))
        sleep(1)
        screenshot("set-sheet")
        app.textFields["sheet-reps"].tap()
        XCTAssertTrue(app.toolbars.buttons["Done"].waitForExistence(timeout: 2), "the decimal pad needs a way out")
        sleep(1)
        screenshot("set-sheet-keyboard")
        app.toolbars.buttons["Done"].tap()
        type("Extra set after 1 hour", into: note)
        app.buttons["sheet-save"].tap()
        waitForLabel(of: app.buttons["set-3"], containing: "Extra set after 1 hour")

        app.navigationBars.buttons["Today"].tap()
        let entry = app.buttons["entry-pullups"]
        XCTAssertTrue(entry.waitForExistence(timeout: 3))
        XCTAssertTrue(entry.label.contains("6.5 · 5.5 · 4.5+10"), entry.label)

        // A second exercise, then reorder and remove in edit mode.
        app.buttons["add-exercise"].tap()
        app.buttons["add-option-dips"].tap()
        XCTAssertTrue(app.buttons["log-set"].waitForExistence(timeout: 3))
        type("12", into: app.textFields["draft-reps"])
        app.buttons["log-set"].tap()
        XCTAssertTrue(app.buttons["set-1"].waitForExistence(timeout: 3))
        app.navigationBars.buttons["Today"].tap()
        XCTAssertEqual(app.staticTexts["day-total"].label, "2 exercises · 4 sets · 28.5 reps")
        screenshot("today-logged")

        app.buttons["edit-button"].tap()
        XCTAssertTrue(app.buttons["remove-dips"].waitForExistence(timeout: 2))
        app.buttons["Move up: Dips"].tap()
        XCTAssertLessThan(app.buttons["entry-dips"].frame.minY, app.buttons["entry-pullups"].frame.minY)
        sleep(1)
        screenshot("today-edit")
        app.buttons["remove-dips"].tap()
        XCTAssertFalse(app.buttons["entry-dips"].waitForExistence(timeout: 1))
        app.buttons["edit-button"].tap()

        // It's all still there after a relaunch.
        app.terminate()
        let relaunched = launch(reset: false)
        XCTAssertTrue(relaunched.buttons["entry-pullups"].waitForExistence(timeout: 5))
        XCTAssertEqual(relaunched.staticTexts["day-total"].label, "1 exercise · 3 sets · 16.5 reps")
    }

    func testHistory() {
        let app = launch()
        app.tabBars.buttons["History"].tap()
        let day = app.buttons["history-2026-11-29"]
        XCTAssertTrue(day.waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["log-past-workout"].exists)
        screenshot("history")

        day.tap()
        XCTAssertTrue(app.staticTexts["Sunday"].waitForExistence(timeout: 3))
        XCTAssertEqual(app.staticTexts["day-total"].label, "3 exercises · 9 sets · 139 reps")
        screenshot("history-day")

        app.buttons["entry-crunch"].tap()
        let set2 = app.buttons["set-2"]
        XCTAssertTrue(set2.waitForExistence(timeout: 3))
        XCTAssertEqual(set2.label, "Set 2: 22 reps, 45 pounds. Dropped to 40 lb mid-set")
        XCTAssertEqual(app.textFields["draft-reps"].value as? String, "20", "starts from the day's last set")
        XCTAssertEqual(app.buttons["log-set"].label, "Log set 4")
        XCTAssertFalse(app.otherElements["last-session"].exists, "the crunch was first logged that day")
        screenshot("exercise-past")

        app.navigationBars.buttons["Sun 11/29"].tap()
        app.navigationBars.buttons["History"].tap()
        XCTAssertTrue(app.buttons["history-2026-09-22"].waitForExistence(timeout: 3) || app.buttons["history-2026-11-29"].exists)
    }

    func testPastDays() {
        let app = launch()

        // Today's date opens the picker. Today is ringed, future days are off.
        app.buttons["change-date"].tap()
        XCTAssertTrue(app.staticTexts["Go to date"].waitForExistence(timeout: 3))
        XCTAssertEqual(app.staticTexts["cal-title"].label, "November 2026")
        XCTAssertTrue(app.buttons["cal-2026-11-30"].isSelected)
        XCTAssertEqual(app.buttons["cal-2026-11-29"].label, "Sunday, November 29, has a workout")
        XCTAssertFalse(app.buttons["cal-next"].isEnabled, "no going past this month")
        sleep(1)
        screenshot("date-picker")

        // A logged day opens in the Today tab, with a way back to Today.
        app.buttons["cal-2026-11-29"].tap()
        XCTAssertTrue(app.staticTexts["Sunday"].waitForExistence(timeout: 3))
        XCTAssertEqual(app.staticTexts["day-total"].label, "3 exercises · 9 sets · 139 reps")
        XCTAssertTrue(app.navigationBars.buttons["Today"].exists)

        // Swap it for an empty day in October and log a workout there.
        app.buttons["change-date"].tap()
        XCTAssertTrue(app.buttons["cal-2026-11-29"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["cal-2026-11-29"].isSelected)
        app.buttons["cal-prev"].tap()
        XCTAssertEqual(app.staticTexts["cal-title"].label, "October 2026")
        app.buttons["cal-2026-10-28"].tap()
        XCTAssertTrue(app.staticTexts["Wednesday"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["No exercises yet"].exists)
        app.buttons["add-exercise"].tap()
        let pullups = app.buttons["add-option-pullups"]
        XCTAssertTrue(pullups.waitForExistence(timeout: 3))
        XCTAssertTrue(pullups.label.contains("Last: Sun 10/25 — "), "last session is before the day, not before today: \(pullups.label)")
        pullups.tap()
        XCTAssertTrue(app.buttons["log-set"].waitForExistence(timeout: 3))
        app.buttons["log-set"].tap()
        XCTAssertTrue(app.buttons["set-1"].waitForExistence(timeout: 3))
        app.navigationBars.buttons["Wed 10/28"].tap()
        XCTAssertTrue(app.buttons["entry-pullups"].waitForExistence(timeout: 3))
        sleep(1)
        screenshot("past-day-in-today-tab")

        // Back to Today, which is still empty; the October day is in History.
        app.navigationBars.buttons["Today"].tap()
        XCTAssertTrue(app.staticTexts["No exercises yet"].waitForExistence(timeout: 3))
        app.tabBars.buttons["History"].tap()
        XCTAssertTrue(app.buttons["history-2026-10-28"].waitForExistence(timeout: 3))

        // History's own button opens the picker with nothing selected.
        app.buttons["log-past-workout"].tap()
        XCTAssertTrue(app.staticTexts["Log past workout"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["cal-2026-11-30"].isSelected)
        XCTAssertFalse(app.buttons["cal-2026-10-28"].exists, "opens on this month")
        app.buttons["cal-2026-11-28"].tap()
        XCTAssertTrue(app.staticTexts["Saturday"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.navigationBars.buttons["History"].exists)
        screenshot("history-past-day")
    }

    func testProgress() {
        let app = launch()
        app.tabBars.buttons["Progress"].tap()
        let latest = app.staticTexts["latest-value"]
        XCTAssertTrue(latest.waitForExistence(timeout: 3))
        XCTAssertEqual(latest.label, "6 reps")
        XCTAssertEqual(app.staticTexts["delta"].label, "\u{2212}0.5 reps since Sun 10/25")
        XCTAssertFalse(app.buttons["metric-volume"].exists, "no volume for bodyweight")
        screenshot("progress-pullups")

        app.buttons["chip-deltoid"].swipeLeft()
        app.buttons["chip-hipabd"].tap()
        app.buttons["metric-volume"].tap()
        XCTAssertEqual(latest.label, "7350 lb")
        screenshot("progress-hip-abduction-volume")

        // Back to a bodyweight exercise: Volume falls back to Best set.
        app.buttons["chip-hipabd"].swipeRight()
        app.buttons["chip-dips"].tap()
        XCTAssertEqual(latest.label, "10 reps")
        XCTAssertTrue(app.buttons["metric-best"].isSelected)
    }
}
