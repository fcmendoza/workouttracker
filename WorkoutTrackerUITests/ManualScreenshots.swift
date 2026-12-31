import XCTest

/// Takes the pictures for docs/manual.md from a copy of the real log, rather
/// than the seed. It only runs when the test runner is given the log:
///
///     sh scripts/manual-screenshots.sh <workouts-export.json>
///
/// which passes it as `TEST_RUNNER_WORKOUTTRACKER_IMPORT`, frames the full
/// screens in the iPhone chrome and writes docs/images. Nothing is logged or
/// changed, so the pictures show the log as it is.
final class ManualScreenshots: XCTestCase {
    /// The last workout day in the export the manual was made from.
    private let today = "2026-12-29"
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        let log = ProcessInfo.processInfo.environment["WORKOUTTRACKER_IMPORT"]
        try XCTSkipIf(log == nil, "Run scripts/manual-screenshots.sh to make the manual's pictures")
        app = XCUIApplication()
        app.launchEnvironment["WORKOUTTRACKER_TODAY"] = today
        app.launchEnvironment["WORKOUTTRACKER_RESET"] = "1"
        app.launchEnvironment["WORKOUTTRACKER_IMPORT"] = log
        app.launch()
    }

    private func shot(_ name: String) {
        sleep(1)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    /// A close-up: the full width of the screen, from just above the
    /// elements to just below them.
    private func crop(_ name: String, _ elements: [XCUIElement], above: CGFloat = 8, below: CGFloat = 8) {
        sleep(1)
        let image = XCUIScreen.main.screenshot().image
        let frame = elements.map(\.frame).reduce(CGRect.null) { $0.union($1) }
        let area = CGRect(x: 0, y: frame.minY - above, width: image.size.width, height: frame.height + above + below)
            .intersection(CGRect(origin: .zero, size: image.size))
        let pixels = CGRect(x: area.minX * image.scale, y: area.minY * image.scale,
                            width: area.width * image.scale, height: area.height * image.scale).integral
        guard let cropped = image.cgImage?.cropping(to: pixels) else { return XCTFail("couldn't crop \(name)") }
        let attachment = XCTAttachment(image: UIImage(cgImage: cropped, scale: image.scale, orientation: .up))
        attachment.name = "crop-" + name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func testManualScreens() {
        // Today, with the day's workout.
        let pullups = app.buttons["entry-pullups"]
        XCTAssertTrue(pullups.waitForExistence(timeout: 5))
        shot("today")
        crop("day-header", [app.staticTexts["Today"].firstMatch, app.buttons["change-date"], app.buttons["next-day"], app.staticTexts["day-total"]],
             above: 12, below: 6)
        crop("card", [pullups], above: 6, below: 6)

        // Scrolled down to the day's notes.
        app.swipeUp()
        XCTAssertTrue(app.descendants(matching: .any)["day-note"].firstMatch.waitForExistence(timeout: 3))
        shot("day-notes")
        app.swipeDown()

        app.buttons["edit-button"].tap()
        XCTAssertTrue(app.buttons["remove-pullups"].waitForExistence(timeout: 3))
        shot("today-edit")
        app.buttons["edit-button"].tap()

        app.buttons["add-exercise"].tap()
        XCTAssertTrue(app.buttons["add-option-squats"].waitForExistence(timeout: 3))
        shot("add-exercise")
        app.buttons["sheet-cancel"].tap()

        // An exercise: last session on top, the day's sets, the composer below.
        pullups.tap()
        let log = app.buttons["log-set"]
        XCTAssertTrue(log.waitForExistence(timeout: 3))
        shot("exercise")
        crop("last-session", [app.descendants(matching: .any)["last-session"].firstMatch, app.staticTexts["last-note"]], below: 10)
        crop("composer", ["draft-reps-minus", "draft-lb-plus", "log-set"].map { app.buttons[$0] }, above: 34, below: 14)

        app.buttons["set-1"].tap()
        XCTAssertTrue(app.textFields["sheet-note"].waitForExistence(timeout: 3))
        shot("set-sheet")
        app.buttons["sheet-cancel"].tap()

        app.buttons["set-2"].swipeUp()
        XCTAssertTrue(app.descendants(matching: .any)["exercise-note"].firstMatch.waitForExistence(timeout: 3))
        shot("exercise-notes")
        app.navigationBars.buttons["Today"].tap()

        // Another day, from the date picker.
        app.buttons["change-date"].tap()
        XCTAssertTrue(app.buttons["cal-2026-12-27"].waitForExistence(timeout: 3))
        shot("date-picker")
        app.buttons["cal-2026-12-27"].tap()
        XCTAssertTrue(app.staticTexts["Sunday"].waitForExistence(timeout: 3))
        shot("past-day")
        app.buttons["jump-today"].tap()

        app.tabBars.buttons["History"].tap()
        XCTAssertTrue(app.buttons["history-\(today)"].waitForExistence(timeout: 3))
        shot("history")

        // Progress: pull-ups, then hip abduction's volume.
        app.tabBars.buttons["Progress"].tap()
        let latest = app.staticTexts["latest-value"]
        XCTAssertTrue(latest.waitForExistence(timeout: 3))
        shot("progress")
        crop("progress-top", [app.buttons["chip-pullups"], latest, app.staticTexts["delta"]], above: 10, below: 12)
        app.buttons["chip-hipabd"].tap()
        app.buttons["metric-volume"].tap()
        shot("progress-volume")

        // Settings, and Today in the other three themes.
        app.tabBars.buttons["Today"].tap()
        XCTAssertTrue(app.buttons["settings-button"].waitForExistence(timeout: 3))
        app.buttons["settings-button"].tap()
        XCTAssertTrue(app.buttons["theme-blue"].waitForExistence(timeout: 3))
        shot("settings")
        for theme in ["dark", "drip", "ember"] {
            if !app.buttons["theme-\(theme)"].exists { app.buttons["settings-button"].tap() }
            XCTAssertTrue(app.buttons["theme-\(theme)"].waitForExistence(timeout: 3))
            app.buttons["theme-\(theme)"].tap()
            app.buttons["sheet-cancel"].tap()
            XCTAssertTrue(pullups.waitForExistence(timeout: 3))
            shot("theme-\(theme)")
        }
    }
}
