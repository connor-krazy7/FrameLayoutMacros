// swift-tools-version: 6.0

import CompilerPluginSupport
import PackageDescription

let package = Package(
    name: "FrameLayoutMacros",
    // The plugin is a host tool, so macOS appears here even though the library it serves is iOS-only.
    platforms: [.iOS(.v17), .macOS(.v13)],
    products: [
        .library(name: "FrameLayoutMacros", targets: ["FrameLayoutMacros"]),
    ],
    dependencies: [
        // Declared but imported by nothing outside the tests: it is what stops the resolver pairing a
        // macro release with a core too old for what it generates.
        .package(path: "../FrameLayout"),
        // Deliberately wide, so a consumer who already pulls swift-syntax resolves one shared copy.
        .package(url: "https://github.com/swiftlang/swift-syntax", "509.0.0" ..< "605.0.0"),
        .package(url: "https://github.com/pointfreeco/swift-macro-testing", from: "0.6.0"),
    ],
    targets: [
        .target(
            name: "FrameLayoutMacros",
            dependencies: ["FrameLayoutMacrosPlugin"],
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
            ]
        ),
        // A scratch target for seeing the macros applied. It builds for the host, so it cannot import
        // FrameLayout and stands its own protocol up instead — a demonstration of the generator, not of
        // integration.
        .executableTarget(
            name: "Background",
            dependencies: ["FrameLayoutMacros"],
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
            ]
        ),
        .macro(
            name: "FrameLayoutMacrosPlugin",
            dependencies: [
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
            ]
        ),
        // Split by platform, because the two halves cannot share a destination: the plugin is a host
        // tool, so expansion snapshots only build for macOS, while anything importing FrameLayout only
        // builds for iOS. `make test` runs both.
        .testTarget(
            name: "FrameLayoutMacrosTests",
            dependencies: [
                "FrameLayoutMacros",
                .target(name: "FrameLayoutMacrosPlugin", condition: .when(platforms: [.macOS])),
                .product(name: "MacroTesting", package: "swift-macro-testing", condition: .when(platforms: [.macOS])),
                .product(name: "FrameLayout", package: "FrameLayout", condition: .when(platforms: [.iOS])),
            ],
            swiftSettings: [
                .enableUpcomingFeature("MemberImportVisibility"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)
