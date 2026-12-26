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
#if canImport(UIKit)
import UIKit
#endif

extension PickerViewOutput {
    public var weakReferenced: any PickerViewOutput {
        return WeakRefVirtualProxy(self)
    }
}

extension WeakRefVirtualProxy: PickerViewOutput where T: PickerViewOutput {

    public func display(model: PickerViewPresentableModel?) {
        object?.display(model: model)
    }
    public func display(selectedRow: PickerViewPresentableModel.SelectedRow?) {
        object?.display(selectedRow: selectedRow)
    }

    public var componentsCount: (() -> Int?)? {
        get { return object?.componentsCount }
        set { object?.componentsCount = newValue }
    }
    public var rowsCount: (() -> Int)? {
        get { return object?.rowsCount }
        set { object?.rowsCount = newValue }
    }
    public var titleForRowAt: ((Int) -> String?)? {
        get { return object?.titleForRowAt }
        set { object?.titleForRowAt = newValue }
    }
    public var didSelectAt: ((Int) -> Void)? {
        get { return object?.didSelectAt }
        set { object?.didSelectAt = newValue }
    }
}
#endif
