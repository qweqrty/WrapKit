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

extension ApplicationLifecycleOutput {
    public var mainQueueDispatched: any ApplicationLifecycleOutput {
        MainQueueDispatchDecorator(decoratee: self)
    }
}

extension MainQueueDispatchDecorator: ApplicationLifecycleOutput where T: ApplicationLifecycleOutput {

    public func applicationWillEnterForeground() {
        dispatch { [weak self] in
            self?.decoratee.applicationWillEnterForeground()
        }
    }
    public func applicationDidEnterBackground() {
        dispatch { [weak self] in
            self?.decoratee.applicationDidEnterBackground()
        }
    }
    public func applicationDidBecomeActive() {
        dispatch { [weak self] in
            self?.decoratee.applicationDidBecomeActive()
        }
    }
    public func applicationWillResignActive() {
        dispatch { [weak self] in
            self?.decoratee.applicationWillResignActive()
        }
    }
    public func applicationDidChange(userInterfaceStyle: UserInterfaceStyle) {
        dispatch { [weak self] in
            self?.decoratee.applicationDidChange(userInterfaceStyle: userInterfaceStyle)
        }
    }
    public func composed(with output: ApplicationLifecycleOutput) {
        dispatch { [weak self] in
            self?.decoratee.composed(with: output)
        }
    }

}
#endif
