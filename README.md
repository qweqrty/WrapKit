# WrapKit

SDK privacy declarations and release checks: [docs/PRIVACY.md](docs/PRIVACY.md).

## Swift package products

- `WrapKit` keeps the complete SDK import surface, including `AppPermissions`, `CurrentLocationProvider` and media pickers. Existing `import WrapKit` clients continue to use the same public names, including module-qualified names such as `WrapKit.AppPermissions`, after rebuilding.
- `WrapKitEssentials` contains the common, networking, storage, and UI helpers without `AppPermissions`, `CurrentLocationProvider` or the media-picker implementation. The location types (`CurrentLocation`, `CurrentLocationError`, `CurrentLocationProviding`) live in PlatformFeatures together with the provider. Apps that do not use these features should depend on and import this product.
- `WrapKitPlatformFeatures` adds permission helpers, the Core Location provider and media pickers, and depends on Essentials. Import it explicitly when using these features with Essentials.
- `WrapKitGame` depends on Essentials in SwiftPM, so game consumers do not acquire platform features transitively. The game API is unchanged.
- `WrapKitTestUtils` uses Essentials for SwiftPM test helpers.

This split changes the defining Swift module of existing types. It preserves public source calls after rebuilding the package and consumers, but does not preserve ABI, mangled symbols, or module names stored by reflection, serialization, or runtime lookup. SDK tests needing internal declarations use `@testable import WrapKitEssentials` in SwiftPM. The Tuist projects continue to compile the original monolithic `WrapKit` framework; the existing CocoaPods configuration is unchanged and does not expose the new products.

Use only Essentials and Game in a consumer that must omit permission helpers. Adding the complete WrapKit facade or PlatformFeatures to the same app intentionally includes those features again. Verify the actual Release executable and embedded frameworks; source exclusions and `DEAD_CODE_STRIPPING` alone do not establish absence of sensitive APIs.

For the package compatibility regression, run `LegacyWrapKitImportTests` and `GameLanguageStorageTests` on an iOS simulator with the `WrapKit-Package` scheme. The legacy regression binds permission methods without invoking them and checks both unqualified and module-qualified names. It does not grant permissions or exercise a picker UI.

## Project generation

Run `make project`. The command uses the first working Tuist installation found in `PATH`, including Homebrew and mise shims.

- Registry-capable Tuist versions resolve available packages through Tuist Registry and automatically fall back to Git for packages that are not present there.
- Older Tuist versions continue to work through Git resolution.
- If Tuist is missing, the command asks before downloading the pinned, checksum-verified distribution into the user cache. Declining cancels without changing generated sources.
- When dependency locks need regeneration, any different installed Tuist version keeps working normally; the pinned resolver is cached automatically only for that deterministic lock update.
- In a non-interactive shell, install Tuist yourself or run `make tuist-download` explicitly before `make project`.
- To bypass Registry manually, run `TUIST_USE_REGISTRY=0 make project`.

CI uses `make ci-project`, which downloads the same pinned distribution non-interactively and then runs the regular `make project` flow.

After changing dependencies in `Tuist/Package.swift`, run the usual `make project`. It detects the manifest change and automatically regenerates `Tuist/Package.resolved` for Git fallback, `Tuist/Package.registry.resolved` for Registry-first resolution, and their integrity state with the pinned CI Tuist version. Do not edit package kinds or lock state manually: SwiftPM uses Registry when the package is available and falls back to Git when it is not. CI only verifies that all generated files were committed and never rewrites them silently.

Keep versions in `Tuist/Package.swift` exact so CI uses the same versions in both resolver modes. The root `Package.swift` is the public library manifest and has its own independent `Package.resolved`; compatible version ranges there are intentional.

Dependency caching is CI-only and requires no local setup or cleanup. CI caches only SwiftPM downloads, never `Tuist/.build` or DerivedData, and publishes a cache only after a successful Registry resolution on `main`. Local `make project` uses the normal system SwiftPM cache; the optional downloaded Tuist distribution is stored under the standard macOS `~/Library/Caches/WrapKit` location.
