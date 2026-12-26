// swift-tools-version: 5.8
import PackageDescription

let package = Package(
    name: "WrapKit",
    platforms: [
        .iOS(.v15),
        .macOS(.v10_15),
        .tvOS(.v15),
        .watchOS(.v8)
    ],
    products: [
        .library(
            name: "WrapKit",
            targets: ["WrapKit"]),
        .library(
            name: "WrapKitEssentials",
            targets: ["WrapKitEssentials"]),
        .library(
            name: "WrapKitPlatformFeatures",
            targets: ["WrapKitPlatformFeatures"]),
        .library(
            name: "WrapKitGame",
            targets: ["WrapKitGame"]),
        .library(
            name: "WrapKitTestUtils",
            targets: ["WrapKitTestUtils"])
    ],
    dependencies: [
        .package(url: "https://github.com/airbnb/lottie-spm", from: "4.5.0"),
        .package(url: "https://github.com/onevcat/Kingfisher.git", exact: "7.12.0")
    ],
    targets: [
        .target(
            name: "WrapKit",
            dependencies: ["WrapKitEssentials", "WrapKitPlatformFeatures"],
            path: "WrapKitFacade",
            resources: [.process("Resources/PrivacyInfo.xcprivacy")]
        ),
        .target(
            name: "WrapKitEssentials",
            dependencies: [
                "Kingfisher",
                .product(name: "Lottie", package: "lottie-spm"),
            ],
            path: "WrapKitCore/Sources",
            exclude: [
                "WrapKitCommon/Presentation/UseCases/Permissions/AppPermissions.swift",
                "WrapKitCommon/Presentation/UseCases/Location/CurrentLocationProvider.swift",
                "WrapKitUI/UIKit/Screens/MediaPicker",
            ],
            resources: [.process("Resources/PrivacyInfo.xcprivacy")],
            swiftSettings: [.define("WRAPKIT_ESSENTIALS")]
        ),
        .target(
            name: "WrapKitPlatformFeatures",
            dependencies: ["WrapKitEssentials"],
            path: "WrapKitCore/Sources",
            sources: [
                "WrapKitCommon/Presentation/UseCases/Permissions/AppPermissions.swift",
                "WrapKitCommon/Presentation/UseCases/Location/CurrentLocationProvider.swift",
                "WrapKitUI/UIKit/Screens/MediaPicker",
            ],
            swiftSettings: [.define("WRAPKIT_PLATFORM_FEATURES")]
        ),
        .target(
            name: "WrapKitGame",
            dependencies: [
                "WrapKitEssentials",
                .product(name: "Lottie", package: "lottie-spm"),
            ],
            path: "WrapKitGame/Sources",
            resources: [.process("Resources/PrivacyInfo.xcprivacy")],
            swiftSettings: [.define("WRAPKIT_GAME_ESSENTIALS")]
        ),
        .target(
            name: "WrapKitTestUtils",
            dependencies: [
                "WrapKitEssentials",
            ],
            path: "WrapKitCore/TestUtils",
            swiftSettings: [.define("WRAPKIT_TESTUTILS_ESSENTIALS")],
            linkerSettings: [.linkedFramework("XCTest")]
        ),
        .testTarget(
            name: "WrapKitTests",
            dependencies: [
                "WrapKit",
                "WrapKitEssentials",
                "WrapKitPlatformFeatures",
                "WrapKitGame",
                "WrapKitTestUtils",
                "Kingfisher",
                .product(name: "Lottie", package: "lottie-spm")
            ],
            path: "WrapKitCore/Tests",
            resources: [.process("Resources")],
            swiftSettings: [.define("WRAPKIT_ESSENTIALS_TESTS")]
        ),
    ]
)
