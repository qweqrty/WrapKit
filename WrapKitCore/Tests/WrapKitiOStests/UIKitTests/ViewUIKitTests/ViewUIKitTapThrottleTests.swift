import UIKit
@testable import WrapKit
import XCTest

final class ViewUIKitTapThrottleTests: XCTestCase {
    func test_onPress_withoutTapThrottle_firesEveryTap() {
        let sut = ViewUIKit()
        var callCount = 0
        sut.onPress = { callCount += 1 }

        sut.didTap()
        sut.didTap()

        XCTAssertEqual(callCount, 2)
    }

    func test_onPress_withTapThrottle_ignoresRepeatedTaps() {
        let sut = ViewUIKit()
        var callCount = 0
        sut.onPress = { callCount += 1 }
        tapThrottle = 10_000
        addTeardownBlock { tapThrottle = 0 }

        sut.didTap()
        sut.didTap()

        XCTAssertEqual(callCount, 1)
    }

    func test_onPress_withTapThrottle_isTrackedPerView() {
        let first = ViewUIKit()
        let second = ViewUIKit()
        var callCount = 0
        first.onPress = { callCount += 1 }
        second.onPress = { callCount += 1 }
        tapThrottle = 10_000
        addTeardownBlock { tapThrottle = 0 }

        first.didTap()
        second.didTap()

        XCTAssertEqual(callCount, 2)
    }
}
