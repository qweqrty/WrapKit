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
#if canImport(Foundation)
import Foundation
#endif

public final class TooltipViewOutputSpy: TooltipViewOutput {

    public init() {}

    public enum Message: HashableWithReflection {
        case displayTooltipModel(tooltipModel: TooltipViewPresentableModel?)
    }

    public private(set) var messages: [Message] = []

    // MARK: - Captured values
    public private(set) var capturedDisplayTooltipModel: [TooltipViewPresentableModel?] = []


    // MARK: - TooltipViewOutput methods
    public func display(tooltipModel: TooltipViewPresentableModel?) {
        capturedDisplayTooltipModel.append(tooltipModel)
        messages.append(.displayTooltipModel(tooltipModel: tooltipModel))
    }

    // MARK: - Properties
}
