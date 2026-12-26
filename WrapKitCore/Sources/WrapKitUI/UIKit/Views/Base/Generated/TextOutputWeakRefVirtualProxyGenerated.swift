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
    public var weakReferenced: any TextOutput {
        return WeakRefVirtualProxy(self)
    }
}

extension WeakRefVirtualProxy: TextOutput where T: TextOutput {

    public func display(model: TextOutputPresentableModel?) {
        object?.display(model: model)
    }
    public func display(textModel: TextOutputPresentableModel.TextModel?) {
        object?.display(textModel: textModel)
    }
    public func display(text: String?) {
        object?.display(text: text)
    }
    public func display(attributes: [TextAttributes]) {
        object?.display(attributes: attributes)
    }
    public func display(htmlString: String?, config: HTMLAttributedStringConfig?) {
        object?.display(htmlString: htmlString, config: config)
    }
    public func display(id: String?, from startAmount: Decimal, to endAmount: Decimal, mapToString: ((Decimal) -> TextOutputPresentableModel.TextModel)?, animationStyle: LabelAnimationStyle, duration: TimeInterval, completion: (() -> Void)?) {
        object?.display(id: id, from: startAmount, to: endAmount, mapToString: mapToString, animationStyle: animationStyle, duration: duration, completion: completion)
    }
    public func display(isHidden: Bool) {
        object?.display(isHidden: isHidden)
    }
    public func display(htmlString: String?) {
        object?.display(htmlString: htmlString)
    }

}
#endif
