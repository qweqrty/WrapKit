import Foundation
import WrapKit
import XCTest

final class LegacyWrapKitImportTests: XCTestCase {
    func testLegacyModuleQualifiedStorageAndGeneratedTypesRemainAvailable() {
        let storage: WrapKit.InMemoryStorage<Int> = InMemoryStorage()
        XCTAssertNil(storage.get())
        XCTAssertEqual(storage, WrapKit.InMemoryStorage<Int>())

        // These references also compile through the monolithic Tuist target.
        let _: WrapKit.UserDefaultsStorage<Bool>.Type = UserDefaultsStorage<Bool>.self
        let _: WrapKit.Resource<Int, Int>.Type = Resource<Int, Int>.self
        let _: WrapKit.ButtonOutputSpy.Type = ButtonOutputSpy.self
    }

    func testLegacyPermissionAndMediaPickerAPIsRemainAvailableWithoutRequestingAccess() {
        let _: WrapKit.AppPermissions.Type = AppPermissions.self
        // Bind the existing signatures without executing any permission request.
        let _ = WrapKit.AppPermissions.requestCameraAccess(permissionCallback:)
        let _ = WrapKit.AppPermissions.requestLibraryAccess(permissionCallback:)
        let _ = WrapKit.AppPermissions.requestLocationAccess(status:permissionCallback:)
        let _ = WrapKit.AppPermissions.requestContactAccess(permissionCallback:)
        let _ = WrapKit.AppPermissions.requestMicrophoneAccess(permissionCallback:)
        let _ = WrapKit.AppPermissions.requestNotificationAccess(permissionCallback:)
        if #available(macOS 11.0, *) {
            let _ = WrapKit.AppPermissions.requestTrackingAccess(permissionCallback:)
        }

        let _: WrapKit.MediaPickerLocalizable.Type = MediaPickerLocalizable.self
        #if canImport(UIKit)
        let _: WrapKit.MediaPickerPresenter.Type = MediaPickerPresenter.self
        let _: WrapKit.MediaPickerManager.Type = MediaPickerManager.self
        let _: WrapKit.MediaPickerFlowSpy.Type = MediaPickerFlowSpy.self
        #endif
    }
}
