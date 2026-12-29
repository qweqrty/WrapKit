import Foundation

public var tapThrottle: Int = 0

public final class TapThrottler {
    private let interval: () -> TimeInterval
    private let currentTime: () -> TimeInterval
    private var lastTapTime: TimeInterval?

    public init(
        interval: @escaping () -> TimeInterval = { TimeInterval(tapThrottle) / 1000 },
        currentTime: @escaping () -> TimeInterval = { ProcessInfo.processInfo.systemUptime }
    ) {
        self.interval = interval
        self.currentTime = currentTime
    }

    public func throttled(_ action: (() -> Void)?) -> (() -> Void)? {
        guard let action else { return nil }
        return { [weak self] in self?.perform(action) }
    }

    public func perform(_ action: (() -> Void)?) {
        guard let action else { return }
        let now = currentTime()
        if let lastTapTime, now - lastTapTime < interval() {
            return
        }
        lastTapTime = now
        action()
    }
}
