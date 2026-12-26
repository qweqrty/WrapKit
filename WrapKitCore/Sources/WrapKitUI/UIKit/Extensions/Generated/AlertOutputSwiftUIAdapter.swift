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
#endif
#if canImport(SwiftUI)
import SwiftUI
#endif
#if canImport(UIKit)
import UIKit
#endif
public class AlertOutputSwiftUIAdapter: ObservableObject, AlertOutput {

    // Initializer
    public init(
    ) {
    }

    @Published public var showAlertModelState: ShowAlertModelState? = nil
    public struct ShowAlertModelState {
        public let model: AlertPresentableModel?
    }
    public func showAlert(model: AlertPresentableModel?) {
        showAlertModelState = .init(
            model: model
        )
    }
    @Published public var showActionSheetModelState: ShowActionSheetModelState? = nil
    public struct ShowActionSheetModelState {
        public let model: AlertPresentableModel?
    }
    public func showActionSheet(model: AlertPresentableModel?) {
        showActionSheetModelState = .init(
            model: model
        )
    }
    @Published public var showTextFieldAlertModelState: ShowTextFieldAlertModelState? = nil
    public struct ShowTextFieldAlertModelState {
        public let model: AlertPresentableModel?
    }
    public func showTextFieldAlert(model: AlertPresentableModel?) {
        showTextFieldAlertModelState = .init(
            model: model
        )
    }
}
