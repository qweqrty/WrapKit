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
#if canImport(Foundation)
import Foundation
#endif
#if canImport(QuartzCore)
import QuartzCore
#endif
#if canImport(UIKit)
import UIKit
#endif
#if canImport(SwiftUI)
import SwiftUI
#endif

extension CardViewOutput {
    public var weakReferenced: any CardViewOutput {
        return WeakRefVirtualProxy(self)
    }
}

extension WeakRefVirtualProxy: CardViewOutput where T: CardViewOutput {

    public func display(model: CardViewPresentableModel?) {
        object?.display(model: model)
    }
    public func display(style: CardViewPresentableModel.Style?) {
        object?.display(style: style)
    }
    public func display(backgroundImage: ImageViewPresentableModel?) {
        object?.display(backgroundImage: backgroundImage)
    }
    public func display(title: TextOutputPresentableModel?) {
        object?.display(title: title)
    }
    public func display(leadingTitles: Pair<TextOutputPresentableModel?, TextOutputPresentableModel?>?) {
        object?.display(leadingTitles: leadingTitles)
    }
    public func display(trailingTitles: Pair<TextOutputPresentableModel?, TextOutputPresentableModel?>?) {
        object?.display(trailingTitles: trailingTitles)
    }
    public func display(leadingImage: ImageViewPresentableModel?) {
        object?.display(leadingImage: leadingImage)
    }
    public func display(secondaryLeadingImage: ImageViewPresentableModel?) {
        object?.display(secondaryLeadingImage: secondaryLeadingImage)
    }
    public func display(trailingImage: ImageViewPresentableModel?) {
        object?.display(trailingImage: trailingImage)
    }
    public func display(secondaryTrailingImage: ImageViewPresentableModel?) {
        object?.display(secondaryTrailingImage: secondaryTrailingImage)
    }
    public func display(subTitle: TextOutputPresentableModel?) {
        object?.display(subTitle: subTitle)
    }
    public func display(valueTitle: TextOutputPresentableModel?) {
        object?.display(valueTitle: valueTitle)
    }
    public func display(bottomSeparator: CardViewPresentableModel.BottomSeparator?) {
        object?.display(bottomSeparator: bottomSeparator)
    }
    public func display(switchControl: SwitchControlPresentableModel?) {
        object?.display(switchControl: switchControl)
    }
    public func display(onPress: (() -> Void)?) {
        object?.display(onPress: onPress)
    }
    public func display(onLongPress: (() -> Void)?) {
        object?.display(onLongPress: onLongPress)
    }
    public func display(isHidden: Bool) {
        object?.display(isHidden: isHidden)
    }
    public func display(isUserInteractionEnabled: Bool?) {
        object?.display(isUserInteractionEnabled: isUserInteractionEnabled)
    }
    public func display(isGradientBorderEnabled: Bool) {
        object?.display(isGradientBorderEnabled: isGradientBorderEnabled)
    }

}
#endif
