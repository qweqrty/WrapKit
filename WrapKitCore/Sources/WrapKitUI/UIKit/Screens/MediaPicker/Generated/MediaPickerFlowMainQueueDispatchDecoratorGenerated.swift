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

extension MediaPickerFlow {
    public var mainQueueDispatched: any MediaPickerFlow {
        MainQueueDispatchDecorator(decoratee: self)
    }
}

extension MainQueueDispatchDecorator: MediaPickerFlow where T: MediaPickerFlow {

    public func showMediaPicker(sourceTypes: [MediaPickerSource], localizable: MediaPickerLocalizable, callback: ((MediaPickerResultType?) -> Void)?) {
        dispatch { [weak self] in
            self?.decoratee.showMediaPicker(sourceTypes: sourceTypes, localizable: localizable, callback: callback)
        }
    }
    public func finish() {
        dispatch { [weak self] in
            self?.decoratee.finish()
        }
    }

}
#endif
