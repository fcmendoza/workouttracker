import XCTest
@testable import WorkoutTracker

/// The composer's starting values and steps, matching the prototype's
/// `draft`, `step`, `decL` and `logSet`.
final class SetDraftTests: XCTestCase {
    private func entry(_ exercise: Exercise, _ sets: [(String, String)]) -> Entry {
        Entry(id: "e", exercise: exercise, sets: sets.map { WorkoutSet(reps: $0.0, lb: $0.1) })
    }

    func testStartsFromTheLastSetThisSession() {
        let today = entry(.pullups, [("6", ""), ("5", "10")])
        let last = entry(.pullups, [("7", "")])
        XCTAssertEqual(SetDraft.start(for: today, lastSession: last), SetDraft(reps: "5", lb: "10"))
    }

    func testThenFromTheFirstSetLastTime() {
        let last = entry(.hipabd, [("30", "100"), ("28", "130")])
        XCTAssertEqual(SetDraft.start(for: entry(.hipabd, []), lastSession: last), SetDraft(reps: "30", lb: "100"))
    }

    func testThenFromTheExerciseDefaults() {
        XCTAssertEqual(SetDraft.start(for: entry(.dips, []), lastSession: nil), SetDraft(reps: "6", lb: ""))
        XCTAssertEqual(SetDraft.start(for: entry(.shrugs, []), lastSession: nil), SetDraft(reps: "15", lb: "35"))
        XCTAssertEqual(SetDraft.start(for: entry(.squats, []), lastSession: nil), SetDraft(reps: "8", lb: "115"), "v6: squats start at 8")
    }

    func testRepsStepByOneAndStopAtZero() {
        var draft = SetDraft(reps: "6.5", lb: "")
        draft.stepReps(1)
        XCTAssertEqual(draft.reps, "7.5")
        draft = SetDraft(reps: "0.5", lb: "")
        draft.stepReps(-1)
        XCTAssertEqual(draft.reps, "0")
        XCTAssertFalse(draft.canLog)
        draft = SetDraft(reps: "", lb: "")
        draft.stepReps(1)
        XCTAssertEqual(draft.reps, "1")
        XCTAssertTrue(draft.canLog)
    }

    func testWeightStepsByFiveAndBodyweightGoesBackToBW() {
        var draft = SetDraft(reps: "6", lb: "")
        draft.stepWeight(1, bodyweight: true)
        XCTAssertEqual(draft.lb, "5")
        draft.stepWeight(-1, bodyweight: true)
        XCTAssertEqual(draft.lb, "", "0 added pounds is BW")

        draft = SetDraft(reps: "15", lb: "2.5")
        draft.stepWeight(-1, bodyweight: false)
        XCTAssertEqual(draft.lb, "0")
        draft.stepWeight(1, bodyweight: false)
        XCTAssertEqual(draft.lb, "5")
    }

    func testWeightStepsByTheSettingsStep() {
        var draft = SetDraft(reps: "15", lb: "100")
        draft.stepWeight(1, by: 10, bodyweight: false)
        XCTAssertEqual(draft.lb, "110")
        draft.stepWeight(-1, by: 1, bodyweight: false)
        XCTAssertEqual(draft.lb, "109")

        draft = SetDraft(reps: "6", lb: "")
        draft.stepWeight(1, by: 25, bodyweight: true)
        XCTAssertEqual(draft.lb, "25")
        draft.stepWeight(-1, by: 25, bodyweight: true)
        XCTAssertEqual(draft.lb, "")
    }

    func testSetCardWeight() {
        XCTAssertEqual(Summary.weight(WorkoutSet(reps: "6", lb: ""), of: .pullups), "BW")
        XCTAssertEqual(Summary.weight(WorkoutSet(reps: "6", lb: "10"), of: .pullups), "BW + 10 lb")
        XCTAssertEqual(Summary.weight(WorkoutSet(reps: "30", lb: "100"), of: .hipabd), "100 lb")
        XCTAssertEqual(Summary.weight(WorkoutSet(reps: "15", lb: ""), of: .crunch), "—")
        XCTAssertEqual(Summary.spokenWeight(WorkoutSet(reps: "6", lb: "10"), of: .dips), "bodyweight plus 10 pounds")
    }
}
