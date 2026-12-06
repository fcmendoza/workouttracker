import XCTest
@testable import WorkoutTracker

/// Expected values are what the prototype shows for the seed log.
final class ProgressMathTests: XCTestCase {
    private let days = SeedData.days()

    func testPullUpSessions() {
        let sessions = ProgressMath.sessions(of: .pullups, in: days)
        XCTAssertEqual(sessions.map(\.date), ["2026-10-25", "2026-10-30", "2026-11-06", "2026-11-13", "2026-11-20", "2026-11-24", "2026-11-29"])
        XCTAssertEqual(sessions.map(\.best), [6.5, 6.3, 5.8, 6, 5.4, 6.1, 6])
        XCTAssertEqual(sessions[4].total, 17.6, accuracy: 1e-9)

        let delta = ProgressMath.delta(sessions, .best)
        XCTAssertEqual(delta.text, "\u{2212}0.5 reps since Sun 10/25")
        XCTAssertFalse(delta.isUp)
        XCTAssertEqual(ProgressMath.axisMax(sessions.map(\.best)), 8)
    }

    func testHipAbductionVolume() {
        let sessions = ProgressMath.sessions(of: .hipabd, in: days)
        XCTAssertEqual(sessions.count, 13)
        XCTAssertEqual(sessions.first?.volume, 9830)  // 30×100 + 28×130 + 22×145
        XCTAssertEqual(sessions.last?.volume, 7350)
        XCTAssertEqual(ProgressMath.delta(sessions, .volume).text, "\u{2212}2480 lb since Tue 9/22")
        XCTAssertEqual(ProgressMath.axisMax(sessions.map(\.volume)), 15000)  // 12530 on 10/9
        XCTAssertEqual(ProgressMath.labeledIndices(count: sessions.count), [0, 3, 6, 9, 12])
    }

    func testOneSession() {
        let sessions = ProgressMath.sessions(of: .crunch, in: days)
        XCTAssertEqual(sessions.count, 1)
        XCTAssertEqual(ProgressMath.delta(sessions, .total).text, "First session")
        XCTAssertTrue(ProgressMath.delta(sessions, .total).isUp)
        XCTAssertEqual(ProgressMath.labeledIndices(count: 1), [0])
    }

    func testAxisSteps() {
        XCTAssertEqual(ProgressMath.axisMax([]), 4)
        XCTAssertEqual(ProgressMath.axisMax([2]), 4)
        XCTAssertEqual(ProgressMath.axisMax([12]), 14)    // 13.8 → step 2
        XCTAssertEqual(ProgressMath.axisMax([40]), 50)    // 46 → step 10
        XCTAssertEqual(ProgressMath.axisMax([200]), 300)  // 230 → step 100
    }

    func testLabeledIndicesDontCrowdTheLastOne() {
        XCTAssertEqual(ProgressMath.labeledIndices(count: 7), [0, 2, 4, 6])
        XCTAssertEqual(ProgressMath.labeledIndices(count: 6), [0, 1, 2, 3, 4, 5])
        XCTAssertEqual(ProgressMath.labeledIndices(count: 8), [0, 2, 4, 7], "6 is too close to 7")
    }

    func testVolumeIsOnlyForWeightedExercises() {
        XCTAssertEqual(Metric.available(for: .dips), [.best, .total])
        XCTAssertEqual(Metric.available(for: .shrugs), [.best, .total, .volume])
        XCTAssertEqual(Metric.volume.resolved(for: .pullups), .best)
        XCTAssertEqual(Metric.volume.resolved(for: .shrugs), .volume)
    }
}
