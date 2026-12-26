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
#if canImport(UIKit)
import UIKit
#endif

extension LifeCycleViewOutput {
    public var mainQueueDispatched: any LifeCycleViewOutput {
        MainQueueDispatchDecorator(decoratee: self)
    }
}

extension MainQueueDispatchDecorator: LifeCycleViewOutput where T: LifeCycleViewOutput {

    public func viewDidLoad() {
        dispatch { [weak self] in
            self?.decoratee.viewDidLoad()
        }
    }
    public func viewWillAppear() {
        dispatch { [weak self] in
            self?.decoratee.viewWillAppear()
        }
    }
    public func viewWillDisappear() {
        dispatch { [weak self] in
            self?.decoratee.viewWillDisappear()
        }
    }
    public func viewDidAppear() {
        dispatch { [weak self] in
            self?.decoratee.viewDidAppear()
        }
    }
    public func viewDidDisappear() {
        dispatch { [weak self] in
            self?.decoratee.viewDidDisappear()
        }
    }
    public func viewDidLayoutSubviews() {
        dispatch { [weak self] in
            self?.decoratee.viewDidLayoutSubviews()
        }
    }
    public func composed(with output: LifeCycleViewOutput) {
        dispatch { [weak self] in
            self?.decoratee.composed(with: output)
        }
    }
    public func withAnalytics(eventName: String, parameters: [String: Any], analytics: AnalyticsTracker) {
        dispatch { [weak self] in
            self?.decoratee.withAnalytics(eventName: eventName, parameters: parameters, analytics: analytics)
        }
    }

}
#endif
