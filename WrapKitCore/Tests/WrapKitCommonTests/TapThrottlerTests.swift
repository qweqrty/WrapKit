import WrapKit
import XCTest

final class TapThrottlerTests: XCTestCase {
    func test_defaultTapThrottle_isZero() {
        XCTAssertEqual(tapThrottle, 0)
    }

    func test_perform_withZeroInterval_firesEveryTap() {
        let clock = Clock()
        let sut = TapThrottler(interval: { 0 }, currentTime: { clock.now })
        var callCount = 0

        sut.perform { callCount += 1 }
        sut.perform { callCount += 1 }
        sut.perform { callCount += 1 }

        XCTAssertEqual(callCount, 3)
    }

    func test_perform_withinInterval_ignoresRepeatedTaps() {
        let clock = Clock()
        let sut = TapThrottler(interval: { 0.5 }, currentTime: { clock.now })
        var callCount = 0

        sut.perform { callCount += 1 }
        clock.now += 0.25
        sut.perform { callCount += 1 }
        clock.now += 0.125
        sut.perform { callCount += 1 }

        XCTAssertEqual(callCount, 1)
    }

    func test_perform_afterInterval_firesAgain() {
        let clock = Clock()
        let sut = TapThrottler(interval: { 0.5 }, currentTime: { clock.now })
        var callCount = 0

        sut.perform { callCount += 1 }
        clock.now += 0.5
        sut.perform { callCount += 1 }

        XCTAssertEqual(callCount, 2)
    }

    func test_perform_ignoredTap_doesNotExtendInterval() {
        let clock = Clock()
        let sut = TapThrottler(interval: { 0.5 }, currentTime: { clock.now })
        var callCount = 0

        sut.perform { callCount += 1 }
        clock.now += 0.25
        sut.perform { callCount += 1 }
        clock.now += 0.25
        sut.perform { callCount += 1 }

        XCTAssertEqual(callCount, 2)
    }

    func test_perform_withNilAction_doesNotStartInterval() {
        let clock = Clock()
        let sut = TapThrottler(interval: { 0.5 }, currentTime: { clock.now })
        var callCount = 0

        sut.perform(nil)
        sut.perform { callCount += 1 }

        XCTAssertEqual(callCount, 1)
    }

    func test_perform_readsCurrentGlobalTapThrottle() {
        let clock = Clock()
        let sut = TapThrottler(currentTime: { clock.now })
        var callCount = 0
        tapThrottle = 300
        addTeardownBlock { tapThrottle = 0 }

        sut.perform { callCount += 1 }
        sut.perform { callCount += 1 }
        tapThrottle = 0
        sut.perform { callCount += 1 }

        XCTAssertEqual(callCount, 2)
    }

    func test_perform_globalTapThrottle_isInMilliseconds() {
        let clock = Clock()
        let sut = TapThrottler(currentTime: { clock.now })
        var callCount = 0
        tapThrottle = 300
        addTeardownBlock { tapThrottle = 0 }

        sut.perform { callCount += 1 }
        clock.now += 0.25
        sut.perform { callCount += 1 }
        clock.now += 0.125
        sut.perform { callCount += 1 }

        XCTAssertEqual(callCount, 2)
    }
}

private final class Clock {
    var now: TimeInterval = 100
}
