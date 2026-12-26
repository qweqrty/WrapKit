# SDK privacy

The Swift package and Tuist framework manifests explicitly include `PrivacyInfo.xcprivacy` resources for the targets that use required-reason APIs:

| Target | Source resource | Required reason |
| --- | --- | --- |
| WrapKitEssentials (SwiftPM); WrapKit (Tuist) | `WrapKitCore/Sources/Resources/PrivacyInfo.xcprivacy` | UserDefaults `C56D.1`: the storage wrapper runs when its consumer requests a read or write. |
| WrapKit facade (SwiftPM) | `WrapKitFacade/Resources/PrivacyInfo.xcprivacy` | A matching copy preserves the existing `WrapKit_WrapKit.bundle` privacy resource for complete-SDK consumers. |
| WrapKitGame | `WrapKitGame/Sources/Resources/PrivacyInfo.xcprivacy` | UserDefaults `CA92.1`: game preferences remain in the host app's defaults domain. |

Game language storage reads an app-owned `AppleLanguages` override from the host app's persistent domain. Without an override it uses `Locale.preferredLanguages`; it does not read the system's global defaults domain. Writes and clearing affect the app's override.

SwiftPM's `WrapKitPlatformFeatures` target owns `AppPermissions`, `CurrentLocationProvider` (Core Location) and the entire media-picker implementation. It depends on Essentials; Essentials and Game do not depend on PlatformFeatures or the complete WrapKit facade. The permission helpers retain their existing behavior. An app that uses them must describe its actual purpose and provide the applicable usage-description keys. A privacy manifest does not supply permission-purpose strings.

Consumers importing only `WrapKitEssentials` and `WrapKitGame` must verify that their final Release executable and embedded frameworks omit Contacts and unused capture/photo-library/location/tracking request APIs. Objective-C loading and Swift public-symbol retention can preserve unused code in a monolithic dependency. The target split removes those implementations from the lean dependency graph instead of relying on linker stripping. Other third-party SDKs still need their own binary/privacy audit.

The SDK declares no tracking and no data collection for its own purposes. An app remains responsible for its own API use, configured networking or analytics destinations, and other dependencies. These manifests do not describe client-provided analytics implementations. Dependency manifests, including Kingfisher and Lottie, must remain bundled as well.

The source audit on 2026-10-04 found UserDefaults access in these two targets. No direct calls to the required file-timestamp, disk-space, system-boot-time, or active-keyboard APIs were found. Loading animations use `CACurrentMediaTime`, which is not listed in Apple's current required-reason API categories. Recheck the audit when code or Apple's API list changes.

## Verify and publish

1. Validate all three source property lists with `plutil -lint` and inspect `swift package dump-package`: resources must belong to Essentials, the complete WrapKit facade, and Game respectively. The facade copy must remain identical to the Essentials manifest.
2. Build both a complete-SDK and an Essentials+Game iOS consumer. The complete consumer must include `WrapKit_WrapKit.bundle/PrivacyInfo.xcprivacy`, `WrapKit_WrapKitEssentials.bundle/PrivacyInfo.xcprivacy`, and `WrapKit_WrapKitGame.bundle/PrivacyInfo.xcprivacy`. The lean consumer must include the latter two and omit PlatformFeatures. Inspect the actual Release binary for protected API references. SwiftPM generates a separate `Bundle.module` accessor for each resource target; no public resource accessor is necessary for privacy metadata.
3. Run `WrapKitTests/LegacyWrapKitImportTests`, `WrapKitTests/GameLanguageStorageTests`, and the consumer app's tests. The compatibility test binds permission signatures without requesting access; language tests preserve the test host's original language preference and process-local argument domain and never write system global preferences. The split preserves the public source import surface after rebuilding, but changes nominal module identity and ABI. Check consumer reflection/runtime assumptions and internal `@testable` imports before an SDK release.
4. Commit and publish an approved SDK release, then update the consumer's exact version and lockfile. Local files do not modify an already published tag. Keep SDK resources in the archive and generate the aggregate privacy report before distribution.

App Store Connect acceptance must be checked on the submitted signed archive. Source checks and a local unsigned build do not establish upload acceptance.

## Verified on 2026-10-04

- Both manifests passed `plutil -lint`; `swift package dump-package` confirmed their explicit target resources and the game dependency of `WrapKitTests`.
- All 3 `GameLanguageStorageTests` passed on iPhone 17 Pro / iOS 26.3.1 through the `WrapKit-Package` scheme with the package test plan's Thread Sanitizer enabled.
- The simulator build contained both SDK privacy resource bundles with the expected reasons. Both target-specific `Bundle.module` accessors compiled without conflicts.
- This patch has not been published as a version. A consumer pinned to an older version still needs an approved new SDK release before these resources reach its production archive.

## Local split verification on 2026-10-11

- `swift package dump-package` passed. The source partition contains 354 Essentials files and 12 PlatformFeatures files, with no overlap. The Game target depends on Essentials.
- All three source privacy plists passed `plutil -lint`; the facade copy matches the Essentials manifest byte for byte.
- The complete SwiftPM SDK, including Essentials, PlatformFeatures, the legacy facade, TestUtils, and all SDK test sources, compiled on iPhone 17e / iOS 27.0 Simulator. Both `LegacyWrapKitImportTests` and all three `GameLanguageStorageTests` passed: 5 passed, 0 failed, 0 skipped, with the package test plan's Thread Sanitizer enabled.
- The built test bundle includes the WrapKit, Essentials, and Game privacy resource bundles. Permission implementation bodies and `Package.resolved` remain unchanged.
- These five selected tests do not establish binary ABI compatibility, picker UI behavior, or permission-request runtime behavior. The Tuist/CocoaPods builds and Sourcery regeneration were not rerun during this check. The consumer's signed Release binary, aggregate privacy report, and Apple validation need separate evidence. No SDK commit, push, tag, or release was made.

## Apple documentation

- [Required-reason API categories and approved reasons](https://developer.apple.com/documentation/bundleresources/app-privacy-configuration/nsprivacyaccessedapitypes/nsprivacyaccessedapitype)
- [Declaring API use separately for an app and an SDK](https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api)
- [Explicit Swift package privacy resources](https://developer.apple.com/documentation/bundleresources/adding-a-privacy-manifest-to-your-app-or-third-party-sdk)
- [Reading a specific UserDefaults persistent domain](https://developer.apple.com/documentation/foundation/userdefaults/persistentdomain(forname:))
