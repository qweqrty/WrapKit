// Generated using Sourcery 2.3.0 — https://github.com/krzysztofzablocki/Sourcery
// DO NOT EDIT
// swiftlint:disable:this file_name
// swiftlint:disable all
// swift-format-ignore-file
// swiftformat:disable all

#if WRAPKIT_ESSENTIALS || WRAPKIT_PLATFORM_FEATURES || canImport(WrapKit)
#if WRAPKIT_PLATFORM_FEATURES
import WrapKitEssentials
#elseif !WRAPKIT_ESSENTIALS
import WrapKit
#endif
#endif
#if canImport(SwiftUI)
import SwiftUI
#endif
#if canImport(Foundation)
import Foundation
#endif
public class TimerOutputSwiftUIAdapter: ObservableObject, TimerOutput {

    // Initializer
    public init(
    ) {
    }

    @Published public var displayTimerInputSecondsRemainingState: DisplayTimerInputSecondsRemainingState? = nil
    public struct DisplayTimerInputSecondsRemainingState {
        public let timerInput: TimerInput
        public let secondsRemaining: Int?
    }
    public func display(timerInput: TimerInput, secondsRemaining: Int?) {
        displayTimerInputSecondsRemainingState = .init(
            timerInput: timerInput, 
            secondsRemaining: secondsRemaining
        )
    }
}
