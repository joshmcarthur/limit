import XCTest
@testable import LimitCore

final class LimitDropDetectorTests: XCTestCase {
    private func detector(startingAt limit: Int) -> LimitDropDetector {
        var d = LimitDropDetector()
        _ = d.observe(limit: limit, speed: 0, tolerance: 3)
        return d
    }

    func testADropWhileOverTheNewLimitAlerts() {
        var d = detector(startingAt: 100)
        XCTAssertTrue(d.observe(limit: 50, speed: 80, tolerance: 3))
    }

    func testADropWhileAlreadyUnderTheNewLimitDoesNot() {
        var d = detector(startingAt: 100)
        XCTAssertFalse(d.observe(limit: 50, speed: 48, tolerance: 3))
    }

    func testTheToleranceDecidesTheEdge() {
        var d = detector(startingAt: 100)
        XCTAssertFalse(d.observe(limit: 50, speed: 52, tolerance: 3))
        var e = detector(startingAt: 100)
        XCTAssertTrue(e.observe(limit: 50, speed: 53, tolerance: 3))
    }

    func testItAlertsOncePerDrop() {
        var d = detector(startingAt: 100)
        XCTAssertTrue(d.observe(limit: 50, speed: 80, tolerance: 3))
        XCTAssertFalse(d.observe(limit: 50, speed: 75, tolerance: 3))
        XCTAssertFalse(d.observe(limit: 50, speed: 70, tolerance: 3))
    }

    func testARiseOrNoChangeDoesNotAlert() {
        var d = detector(startingAt: 50)
        XCTAssertFalse(d.observe(limit: 50, speed: 80, tolerance: 3))
        XCTAssertFalse(d.observe(limit: 100, speed: 80, tolerance: 3))
    }

    func testEachDropInAStepDownAlerts() {
        var d = detector(startingAt: 100)
        XCTAssertTrue(d.observe(limit: 70, speed: 90, tolerance: 3))
        XCTAssertTrue(d.observe(limit: 50, speed: 75, tolerance: 3))
        XCTAssertTrue(d.observe(limit: 30, speed: 55, tolerance: 3))
    }

    func testAfterARiseTheNextDropAlertsAgain() {
        var d = detector(startingAt: 100)
        XCTAssertTrue(d.observe(limit: 50, speed: 80, tolerance: 3))
        XCTAssertFalse(d.observe(limit: 100, speed: 80, tolerance: 3))
        XCTAssertTrue(d.observe(limit: 50, speed: 80, tolerance: 3))
    }

    func testTheFirstLimitSeenIsNotADrop() {
        var d = LimitDropDetector()
        XCTAssertFalse(d.observe(limit: 30, speed: 80, tolerance: 3))
    }

    func testAGapForgetsThePreviousLimit() {
        var d = detector(startingAt: 100)
        XCTAssertFalse(d.observe(limit: nil, speed: 80, tolerance: 3))
        XCTAssertFalse(d.observe(limit: 50, speed: 80, tolerance: 3), "not a drop from anything we knew")
    }

    func testNoSpeedMeansNoAlert() {
        var d = detector(startingAt: 100)
        XCTAssertFalse(d.observe(limit: 50, speed: nil, tolerance: 3))
    }

    func testResetForgetsThePreviousLimit() {
        var d = detector(startingAt: 100)
        d.reset()
        XCTAssertFalse(d.observe(limit: 50, speed: 80, tolerance: 3))
    }
}
