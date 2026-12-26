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
#if canImport(SwiftUI)
import SwiftUI
#endif
#if canImport(CoreGraphics)
import CoreGraphics
#endif
#if canImport(UIKit)
import UIKit
#endif

extension HiddableOutput {
    public var mainQueueDispatched: any HiddableOutput {
        MainQueueDispatchDecorator(decoratee: self)
    }
}

extension MainQueueDispatchDecorator: HiddableOutput where T: HiddableOutput {

    public func display(isHidden: Bool) {
        dispatch { [weak self] in
            self?.decoratee.display(isHidden: isHidden)
        }
    }

}
#endif
