// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "GlassLoupe",
    platforms: [
        .iOS(.v26),
        .macOS(.v26)
    ],
    products: [
        .library(
            name: "GlassLoupe",
            targets: ["GlassLoupe"]
        ),
    ],
    targets: [
        .binaryTarget(
            name: "GlassLoupe",
            path: "Artifacts/GlassLoupe.xcframework"
        ),
    ]
)

