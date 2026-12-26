// Generated using Sourcery — https://github.com/krzysztofzablocki/Sourcery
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
public class TooltipViewOutputSwiftUIAdapter: ObservableObject, TooltipViewOutput {

    // Initializer
    public init(
    ) {
    }

    @Published public var displayTooltipModelState: DisplayTooltipModelState? = nil
    public struct DisplayTooltipModelState {
        public let tooltipModel: TooltipViewPresentableModel?
    }
    public func display(tooltipModel: TooltipViewPresentableModel?) {
        displayTooltipModelState = .init(
            tooltipModel: tooltipModel
        )
    }
}
