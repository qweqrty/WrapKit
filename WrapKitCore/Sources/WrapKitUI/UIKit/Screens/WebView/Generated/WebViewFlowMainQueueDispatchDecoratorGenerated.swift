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

extension WebViewFlow {
    public var mainQueueDispatched: any WebViewFlow {
        MainQueueDispatchDecorator(decoratee: self)
    }
}

extension MainQueueDispatchDecorator: WebViewFlow where T: WebViewFlow {

    public func navigateToWebView(url: URL, style: WebViewStyle, navigationPolicy: WebViewNavigationPolicy?) {
        dispatch { [weak self] in
            self?.decoratee.navigateToWebView(url: url, style: style, navigationPolicy: navigationPolicy)
        }
    }
    public func navigateBack() {
        dispatch { [weak self] in
            self?.decoratee.navigateBack()
        }
    }

}
#endif
