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
#if canImport(Foundation)
import Foundation
#endif

extension TooltipViewOutput {
    public var mainQueueDispatched: any TooltipViewOutput {
        MainQueueDispatchDecorator(decoratee: self)
    }
}

extension MainQueueDispatchDecorator: TooltipViewOutput where T: TooltipViewOutput {

    public func display(tooltipModel: TooltipViewPresentableModel?) {
        dispatch { [weak self] in
            self?.decoratee.display(tooltipModel: tooltipModel)
        }
    }

}
#endif
