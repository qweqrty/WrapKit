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
#if canImport(SwiftUI)
import SwiftUI
#endif
#if canImport(Lottie)
import Lottie
#endif
#if canImport(UIKit)
import UIKit
#endif
public class LottieViewOutputSwiftUIAdapter: ObservableObject, LottieViewOutput {
        @Published public var currentAnimationName: String? = nil

    // Initializer
    public init(
    ) {
    }

    @Published public var displayModelState: DisplayModelState? = nil
    public struct DisplayModelState {
        public let model: LottieViewPresentableModel
    }
    public func display(model: LottieViewPresentableModel) {
        displayModelState = .init(
            model: model
        )
    }
}
