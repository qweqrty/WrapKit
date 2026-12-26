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
#if canImport(UIKit)
import UIKit
#endif
#if canImport(SwiftUI)
import SwiftUI
#endif
#if canImport(CoreGraphics)
import CoreGraphics
#endif

extension TextOutput {
    public var mainQueueDispatched: any TextOutput {
        MainQueueDispatchDecorator(decoratee: self)
    }
}

extension MainQueueDispatchDecorator: TextOutput where T: TextOutput {

    public func display(model: TextOutputPresentableModel?) {
        dispatch { [weak self] in
            self?.decoratee.display(model: model)
        }
    }
    public func display(textModel: TextOutputPresentableModel.TextModel?) {
        dispatch { [weak self] in
            self?.decoratee.display(textModel: textModel)
        }
    }
    public func display(text: String?) {
        dispatch { [weak self] in
            self?.decoratee.display(text: text)
        }
    }
    public func display(attributes: [TextAttributes]) {
        dispatch { [weak self] in
            self?.decoratee.display(attributes: attributes)
        }
    }
    public func display(htmlString: String?, config: HTMLAttributedStringConfig?) {
        dispatch { [weak self] in
            self?.decoratee.display(htmlString: htmlString, config: config)
        }
    }
    public func display(id: String?, from startAmount: Decimal, to endAmount: Decimal, mapToString: ((Decimal) -> TextOutputPresentableModel.TextModel)?, animationStyle: LabelAnimationStyle, duration: TimeInterval, completion: (() -> Void)?) {
        dispatch { [weak self] in
            self?.decoratee.display(id: id, from: startAmount, to: endAmount, mapToString: mapToString, animationStyle: animationStyle, duration: duration, completion: completion)
        }
    }
    public func display(isHidden: Bool) {
        dispatch { [weak self] in
            self?.decoratee.display(isHidden: isHidden)
        }
    }
    public func display(htmlString: String?) {
        dispatch { [weak self] in
            self?.decoratee.display(htmlString: htmlString)
        }
    }

}
#endif
