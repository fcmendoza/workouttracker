import XCTest

/// Drives the app through each screen and attaches a screenshot of it.
/// Export them with `xcrun xcresulttool export attachments` (see ../CLAUDE.md).
///
/// Every test starts from the seed log with Today pinned to Mon 11/30/2026,
/// as in the prototype. From v10 the seed has Hip Thrust on that day.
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
        XCTAssertTrue(app.buttons["entry-hipthrust"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["entry-hipthrust"].label.contains("15×50 · 15×70 · 15×90"), app.buttons["entry-hipthrust"].label)
        XCTAssertEqual(app.staticTexts["day-total"].label, "1 exercise · 3 sets · 45 reps")
        screenshot("today")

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
        XCTAssertEqual(app.staticTexts["day-total"].label, "3 exercises · 7 sets · 73.5 reps")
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
        XCTAssertEqual(relaunched.staticTexts["day-total"].label, "2 exercises · 6 sets · 61.5 reps")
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

    func testExerciseNotes() {
        let app = launch()
        app.tabBars.buttons["History"].tap()
        app.buttons["history-2026-11-29"].tap()
        app.buttons["entry-pullups"].tap()
        let note = app.descendants(matching: .any)["exercise-note"].firstMatch
        XCTAssertTrue(note.waitForExistence(timeout: 3))

        // The composer steps aside while the note is typed.
        note.tap()
        note.typeText("Wide grip, slow negatives")
        XCTAssertFalse(app.buttons["log-set"].exists)
        sleep(1)
        screenshot("exercise-notes-typing")
        app.toolbars.buttons["Done"].tap()
        XCTAssertTrue(app.buttons["log-set"].waitForExistence(timeout: 3))
        sleep(1)
        screenshot("exercise-notes")

        // The day's card shows it, and it survives a relaunch.
        app.navigationBars.buttons["Sun 11/29"].tap()
        let card = app.buttons["entry-pullups"]
        XCTAssertTrue(card.waitForExistence(timeout: 3))
        waitForLabel(of: card, containing: "Wide grip, slow negatives")
        screenshot("day-entry-note")

        app.terminate()
        let relaunched = launch(reset: false)
        // Next time, it's under the last-session banner.
        relaunched.buttons["add-exercise"].tap()
        relaunched.buttons["add-option-pullups"].tap()
        let lastNote = relaunched.staticTexts["last-note"]
        XCTAssertTrue(lastNote.waitForExistence(timeout: 3))
        XCTAssertEqual(lastNote.label, "Last note: \u{201C}Wide grip, slow negatives\u{201D}")
        sleep(1)
        screenshot("exercise-last-note")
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
        XCTAssertTrue(app.buttons["jump-today"].exists)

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

        // Back to Today, which still has only Hip Thrust; the October day is in History.
        app.buttons["jump-today"].tap()
        XCTAssertTrue(app.buttons["entry-hipthrust"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["entry-pullups"].exists)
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

    func testSwipingChangesDay() {
        let app = launch()
        let todayCard = app.buttons["entry-hipthrust"]
        XCTAssertTrue(todayCard.waitForExistence(timeout: 5))
        // Swiping does what ‹ › do: right for the day before. One that starts
        // on a card changes the day without opening it.
        todayCard.swipeRight()
        XCTAssertTrue(app.staticTexts["Sunday"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["jump-today"].exists)
        XCTAssertFalse(app.textFields["draft-reps"].exists, "the card didn't open")
        screenshot("day-swiped")

        app.buttons["entry-pullups"].swipeLeft()
        XCTAssertTrue(todayCard.waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["jump-today"].exists)
        XCTAssertFalse(app.textFields["draft-reps"].exists, "the card didn't open")
        app.buttons["add-exercise"].swipeRight()
        XCTAssertTrue(app.staticTexts["Sunday"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["add-option-squats"].exists, "the sheet didn't open")
        app.buttons["next-day"].tap()
        XCTAssertTrue(todayCard.waitForExistence(timeout: 3))

        // There's no day after today.
        todayCard.swipeLeft()
        sleep(1)
        XCTAssertTrue(todayCard.exists)
        XCTAssertFalse(app.buttons["jump-today"].exists)

        // Scrolling up and down doesn't change the day.
        app.buttons["previous-day"].tap()
        XCTAssertTrue(app.staticTexts["Sunday"].waitForExistence(timeout: 3))
        let low = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.85))
        let high = app.coordinate(withNormalizedOffset: CGVector(dx: 0.55, dy: 0.55))
        low.press(forDuration: 0.05, thenDragTo: high)
        high.press(forDuration: 0.05, thenDragTo: low)
        sleep(1)
        XCTAssertTrue(app.staticTexts["Sunday"].exists)

        // "‹ Today" comes back from any day, and so does tapping the tab.
        app.buttons["jump-today"].tap()
        XCTAssertFalse(app.buttons["jump-today"].waitForExistence(timeout: 1))
        app.buttons["previous-day"].tap()
        XCTAssertTrue(app.staticTexts["Sunday"].waitForExistence(timeout: 3))
        app.tabBars.buttons["Today"].tap()
        XCTAssertTrue(todayCard.waitForExistence(timeout: 3))

        // On a day opened from History, a swipe from the left edge goes back
        // to History rather than to the day before.
        app.tabBars.buttons["History"].tap()
        app.buttons["history-2026-11-29"].tap()
        XCTAssertTrue(app.staticTexts["Sunday"].waitForExistence(timeout: 3))
        app.buttons["entry-deltoid"].swipeRight()
        XCTAssertTrue(app.staticTexts["Saturday"].waitForExistence(timeout: 3))
        app.staticTexts["No exercises yet"].swipeLeft()
        XCTAssertTrue(app.staticTexts["Sunday"].waitForExistence(timeout: 3))
        let edge = app.coordinate(withNormalizedOffset: CGVector(dx: 0.01, dy: 0.5))
        edge.press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)))
        XCTAssertTrue(app.buttons["log-past-workout"].waitForExistence(timeout: 3))
        app.buttons["history-2026-11-29"].tap()
        XCTAssertTrue(app.staticTexts["Sunday"].waitForExistence(timeout: 3), "the back swipe didn't change the day")
    }

    func testSquats() {
        let app = launch()
        app.buttons["add-exercise"].tap()
        let squats = app.buttons["add-option-squats"]
        XCTAssertTrue(squats.waitForExistence(timeout: 3))
        XCTAssertTrue(squats.label.contains("Barbell Squats"), squats.label)
        XCTAssertTrue(squats.label.contains("Barbell"), squats.label)
        XCTAssertTrue(app.buttons["add-option-crunch"].exists, "the whole catalog is listed")
        let thrust = app.buttons["add-option-hipthrust"]
        XCTAssertTrue(thrust.label.contains("Hip Thrust"), thrust.label)
        XCTAssertTrue(thrust.label.contains("Already in this workout"), thrust.label)
        XCTAssertLessThan(thrust.frame.minY, app.buttons["add-option-crunch"].frame.minY, "just before the crunch")
        sleep(1)
        screenshot("add-exercise-sheet-squats")

        // A first-ever set starts at 8 reps of 115 lb.
        squats.tap()
        let reps = app.textFields["draft-reps"], lb = app.textFields["draft-lb"]
        XCTAssertTrue(reps.waitForExistence(timeout: 3))
        XCTAssertEqual(reps.value as? String, "8")
        XCTAssertEqual(lb.value as? String, "115")
        app.buttons["log-set"].tap()
        XCTAssertEqual(app.buttons["set-1"].label, "Set 1: 8 reps, 115 pounds")
        sleep(1)
        screenshot("exercise-squats")

        app.navigationBars.buttons["Today"].tap()
        let entry = app.buttons["entry-squats"]
        XCTAssertTrue(entry.waitForExistence(timeout: 3))
        XCTAssertTrue(entry.label.contains("8×115"), entry.label)

        app.tabBars.buttons["Progress"].tap()
        app.buttons["chip-squats"].tap()
        XCTAssertEqual(app.staticTexts["latest-value"].label, "8 reps")
        XCTAssertTrue(app.buttons["metric-volume"].exists, "squats are weighted")
        app.buttons["metric-volume"].tap()
        XCTAssertEqual(app.staticTexts["latest-value"].label, "920 lb")
        sleep(1)
        screenshot("progress-squats")
    }

    func testDayButtons() {
        let app = launch()
        let previous = app.buttons["previous-day"], next = app.buttons["next-day"]
        XCTAssertTrue(previous.waitForExistence(timeout: 5))
        XCTAssertEqual(previous.label, "Previous day, Sun 11/29")
        XCTAssertEqual(next.label, "No later day")
        XCTAssertFalse(next.isEnabled, "no going past today")

        previous.tap()
        XCTAssertTrue(app.staticTexts["Sunday"].waitForExistence(timeout: 3))
        XCTAssertEqual(app.staticTexts["day-total"].label, "3 exercises · 9 sets · 139 reps")
        XCTAssertEqual(next.label, "Next day, Mon 11/30")
        XCTAssertTrue(next.isEnabled)
        sleep(1)
        screenshot("day-buttons")

        // They work in edit mode too, and leave it.
        app.buttons["edit-button"].tap()
        XCTAssertTrue(app.buttons["remove-pullups"].waitForExistence(timeout: 3))
        previous.tap()
        XCTAssertTrue(app.staticTexts["Saturday"].waitForExistence(timeout: 3))
        next.tap()
        XCTAssertTrue(app.staticTexts["Sunday"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["remove-pullups"].exists)
        next.tap()
        XCTAssertTrue(app.buttons["entry-hipthrust"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["jump-today"].exists)
        XCTAssertFalse(next.isEnabled)

        // On a day from History they move it in place; Back still goes to History.
        app.tabBars.buttons["History"].tap()
        app.buttons["history-2026-11-27"].tap()
        XCTAssertTrue(app.staticTexts["Friday"].waitForExistence(timeout: 3))
        next.tap()
        XCTAssertTrue(app.staticTexts["Saturday"].waitForExistence(timeout: 3))
        app.navigationBars.buttons["History"].tap()
        XCTAssertTrue(app.buttons["log-past-workout"].waitForExistence(timeout: 3))
    }

    func testProgressOpensADay() {
        let app = launch()
        app.tabBars.buttons["Progress"].tap()
        let session = app.buttons["session-2026-11-24"]
        XCTAssertTrue(session.waitForExistence(timeout: 3))
        session.swipeUp()
        sleep(1)
        screenshot("progress-sessions")
        session.tap()
        XCTAssertTrue(app.staticTexts["Tuesday"].waitForExistence(timeout: 3))
        XCTAssertEqual(app.staticTexts["day-total"].label, "4 exercises · 10 sets · 153.2 reps")
        XCTAssertTrue(app.navigationBars.buttons["Progress"].exists)
        sleep(1)
        screenshot("progress-day")

        // ‹ › move it like any day, and the date picker keeps Back on Progress.
        app.buttons["previous-day"].tap()
        XCTAssertTrue(app.staticTexts["Monday"].waitForExistence(timeout: 3))
        app.buttons["change-date"].tap()
        app.buttons["cal-2026-11-29"].tap()
        XCTAssertTrue(app.staticTexts["Sunday"].waitForExistence(timeout: 3))
        app.navigationBars.buttons["Progress"].tap()
        XCTAssertTrue(app.staticTexts["latest-value"].waitForExistence(timeout: 3))
    }

    func testSettings() {
        let app = launch()
        app.buttons["settings-button"].tap()
        let blue = app.buttons["theme-blue"], drip = app.buttons["theme-drip"]
        XCTAssertTrue(blue.waitForExistence(timeout: 3))
        XCTAssertTrue(blue.isSelected)
        XCTAssertFalse(drip.isSelected)
        XCTAssertTrue(app.buttons["day-step-everyDay"].isSelected)
        XCTAssertFalse(app.switches.firstMatch.exists, "no Show last session switch")
        let step = app.staticTexts["weight-step"]
        XCTAssertEqual(step.label, "Weight step, 5 pounds")
        sleep(1)
        screenshot("settings")

        // Each change applies at once.
        app.buttons["day-step-workoutDays"].tap()
        XCTAssertTrue(app.buttons["day-step-workoutDays"].isSelected)
        app.buttons["weight-step-plus"].tap()
        waitForLabel(of: step, containing: "10 pounds")
        drip.tap()
        XCTAssertTrue(drip.isSelected)
        XCTAssertFalse(blue.isSelected)
        sleep(1)
        screenshot("settings-drip")
        app.buttons["sheet-cancel"].tap()

        // Workout days only: ‹ skips Sat 11/28, which has no workout.
        let previous = app.buttons["previous-day"], next = app.buttons["next-day"]
        XCTAssertTrue(previous.waitForExistence(timeout: 3))
        sleep(1)
        screenshot("today-drip")
        previous.tap()
        XCTAssertTrue(app.staticTexts["Sunday"].waitForExistence(timeout: 3))
        XCTAssertEqual(previous.label, "Previous day, Fri 11/27")
        previous.tap()
        XCTAssertTrue(app.staticTexts["Friday"].waitForExistence(timeout: 3))
        next.tap()
        XCTAssertTrue(app.staticTexts["Sunday"].waitForExistence(timeout: 3))
        sleep(1)
        screenshot("day-drip")

        // The last-session banner is always shown, and the weight buttons step by 10.
        app.buttons["entry-pullups"].tap()
        let lb = app.textFields["draft-lb"]
        XCTAssertTrue(lb.waitForExistence(timeout: 3))
        let banner = app.descendants(matching: .any)["last-session"]
        XCTAssertTrue(banner.waitForExistence(timeout: 3))
        XCTAssertTrue(banner.label.hasPrefix("Last · Tue 11/24"), banner.label)
        let before = Double(lb.value as? String ?? "") ?? 0
        app.buttons["draft-lb-plus"].tap()
        XCTAssertEqual(Double(lb.value as? String ?? ""), before + 10)
        screenshot("exercise-drip")

        app.tabBars.buttons["History"].tap()
        XCTAssertTrue(app.buttons["log-past-workout"].waitForExistence(timeout: 3))
        screenshot("history-drip")
        app.tabBars.buttons["Progress"].tap()
        XCTAssertTrue(app.staticTexts["latest-value"].waitForExistence(timeout: 3))
        screenshot("progress-drip")

        // Remembered after a relaunch.
        app.terminate()
        let again = launch(reset: false)
        again.buttons["settings-button"].tap()
        XCTAssertTrue(again.buttons["theme-drip"].waitForExistence(timeout: 3))
        XCTAssertTrue(again.buttons["theme-drip"].isSelected)
        XCTAssertTrue(again.buttons["day-step-workoutDays"].isSelected)
        XCTAssertEqual(again.staticTexts["weight-step"].label, "Weight step, 10 pounds")
    }

    /// v8's Dark and v9's Ember, picked from the 2×2 grid of themes.
    func testNewThemes() {
        let app = launch()
        app.buttons["settings-button"].tap()
        let cards = ["blue", "dark", "drip", "ember"].map { app.buttons["theme-\($0)"] }
        XCTAssertTrue(cards[0].waitForExistence(timeout: 3))
        XCTAssertTrue(cards.allSatisfy(\.exists))
        XCTAssertEqual(cards[1].label, "Dark theme")
        XCTAssertEqual(cards[3].label, "Ember theme")
        // Two by two: Blue and Dark side by side, Drip and Ember below them.
        XCTAssertEqual(cards[0].frame.minY, cards[1].frame.minY, accuracy: 1)
        XCTAssertLessThan(cards[0].frame.maxX, cards[1].frame.minX)
        XCTAssertGreaterThan(cards[2].frame.minY, cards[0].frame.maxY)
        XCTAssertEqual(cards[2].frame.minX, cards[0].frame.minX, accuracy: 1)

        for (index, name) in [(1, "dark"), (3, "ember")] {
            if !app.buttons["sheet-cancel"].exists { app.buttons["settings-button"].tap() }
            let card = cards[index]
            XCTAssertTrue(card.waitForExistence(timeout: 3))
            card.tap()
            XCTAssertTrue(card.isSelected)
            XCTAssertEqual(cards.filter(\.isSelected).count, 1)
            sleep(1)
            screenshot("settings-\(name)")
            app.buttons["sheet-cancel"].tap()

            app.buttons["previous-day"].tap()
            XCTAssertTrue(app.staticTexts["Sunday"].waitForExistence(timeout: 3))
            sleep(1)
            screenshot("day-\(name)")
            app.buttons["entry-pullups"].tap()
            XCTAssertTrue(app.textFields["draft-reps"].waitForExistence(timeout: 3))
            screenshot("exercise-\(name)")
            app.tabBars.buttons["Progress"].tap()
            XCTAssertTrue(app.staticTexts["latest-value"].waitForExistence(timeout: 3))
            screenshot("progress-\(name)")
            app.tabBars.buttons["History"].tap()
            XCTAssertTrue(app.buttons["log-past-workout"].waitForExistence(timeout: 3))
            screenshot("history-\(name)")
            // Back to Today's first screen.
            app.tabBars.buttons["Today"].tap()
            app.tabBars.buttons["Today"].tap()
            XCTAssertTrue(app.staticTexts["Today"].waitForExistence(timeout: 3))
            app.buttons["settings-button"].tap()
        }

        // Remembered after a relaunch.
        app.terminate()
        let again = launch(reset: false)
        again.buttons["settings-button"].tap()
        XCTAssertTrue(again.buttons["theme-ember"].waitForExistence(timeout: 3))
        XCTAssertTrue(again.buttons["theme-ember"].isSelected)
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

        // v7 moved Hip abduction up to third, after Squats.
        app.buttons["chip-hipabd"].tap()
        app.buttons["metric-volume"].tap()
        XCTAssertEqual(latest.label, "7350 lb")
        screenshot("progress-hip-abduction-volume")

        // Back to a bodyweight exercise: Volume falls back to Best set.
        let dips = app.buttons["chip-dips"]
        if !dips.isHittable { app.buttons["chip-hipabd"].swipeLeft() }
        dips.tap()
        XCTAssertEqual(latest.label, "10 reps")
        XCTAssertTrue(app.buttons["metric-best"].isSelected)

        // v10: Hip Thrust, logged once on 11/30, and the crunch's chip is "HA Crunch".
        let thrust = app.buttons["chip-hipthrust"]
        // The last chips are off screen, so scroll the row first.
        dips.swipeLeft()
        sleep(1)
        XCTAssertEqual(thrust.label, "Hip thrust")
        XCTAssertEqual(app.buttons["chip-crunch"].label, "HA Crunch")
        thrust.tap()
        XCTAssertTrue(app.buttons["metric-volume"].isSelected, "Volume, picked for hip abduction, comes back")
        XCTAssertEqual(latest.label, "3150 lb")
        XCTAssertEqual(app.staticTexts["delta"].label, "First session")
        app.buttons["metric-best"].tap()
        XCTAssertEqual(latest.label, "15 reps")
        app.buttons["metric-volume"].tap()
        XCTAssertTrue(app.buttons["session-2026-11-30"].exists)
        sleep(1)
        screenshot("progress-hip-thrust")
    }
}
