// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "CmuxTmuxPlugin",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "CmuxTmuxPlugin",
            targets: ["CmuxTmuxPlugin"]
        ),
    ],
    targets: [
        // Mirror of the Cmdr core plugin contract (host API 1.0). Kept local so
        // this package builds and tests standalone on any platform.
        .target(
            name: "CmuxPluginAPI",
            swiftSettings: [
                .swiftLanguageMode(.v6),
                .enableUpcomingFeature("ExistentialAny"),
                .enableUpcomingFeature("InternalImportsByDefault"),
            ]
        ),
        .target(
            name: "CmuxTmuxPlugin",
            dependencies: ["CmuxPluginAPI"],
            swiftSettings: [
                .swiftLanguageMode(.v6),
                .enableUpcomingFeature("ExistentialAny"),
                .enableUpcomingFeature("InternalImportsByDefault"),
            ]
        ),
        .testTarget(
            name: "CmuxTmuxPluginTests",
            dependencies: ["CmuxTmuxPlugin", "CmuxPluginAPI"],
            swiftSettings: [
                .swiftLanguageMode(.v6),
                .enableUpcomingFeature("ExistentialAny"),
                .enableUpcomingFeature("InternalImportsByDefault"),
            ]
        ),
    ]
)
