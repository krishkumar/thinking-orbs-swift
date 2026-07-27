// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ThinkingOrbs",
    platforms: [
        .iOS(.v15),
        .macOS(.v12),
        .tvOS(.v15),
        .watchOS(.v8),
        .visionOS(.v1)
    ],
    products: [
        .library(name: "ThinkingOrbs", targets: ["ThinkingOrbs"]),
        // the preview scenes, shared by the Xcode canvas, the demo app and
        // the screenshot renderer
        .library(name: "ThinkingOrbsPreviews", targets: ["ThinkingOrbsPreviews"]),
        .executable(name: "ThinkingOrbsDemo", targets: ["ThinkingOrbsDemo"]),
        .executable(name: "ThinkingOrbsSnapshots", targets: ["ThinkingOrbsSnapshots"])
    ],
    targets: [
        .target(name: "ThinkingOrbs"),
        .target(name: "ThinkingOrbsPreviews", dependencies: ["ThinkingOrbs"]),
        .executableTarget(name: "ThinkingOrbsDemo", dependencies: ["ThinkingOrbsPreviews"]),
        .executableTarget(name: "ThinkingOrbsSnapshots", dependencies: ["ThinkingOrbsPreviews"]),
        .testTarget(
            name: "ThinkingOrbsTests",
            dependencies: ["ThinkingOrbs"],
            resources: [.process("Fixtures")]
        )
    ]
)
