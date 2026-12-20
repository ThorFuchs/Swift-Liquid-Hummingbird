// swift-tools-version: 6.4
// SPDX-License-Identifier: Apache-2.0
import PackageDescription

let package = Package(
    name: "Swift-Liquid-Hummingbird",
    // Swift-Liquid's floor is macOS 15; Hummingbird 2 needs macOS 14. Linux is the primary platform.
    platforms: [.macOS(.v15)],
    products: [
        .library(name: "LiquidHummingbird", targets: ["LiquidHummingbird"]),
    ],
    dependencies: [
        .package(url: "https://github.com/ThorFuchs/Swift-Liquid.git", from: "4.0.0"),
        // The adapter needs none of Hummingbird's optional traits. Applications keep
        // Hummingbird's default traits through their own Hummingbird dependency.
        .package(url: "https://github.com/hummingbird-project/hummingbird.git", from: "2.29.0", traits: []),
    ],
    targets: [
        .target(name: "LiquidHummingbird", dependencies: [
            .product(name: "Liquid", package: "Swift-Liquid"),
            .product(name: "Hummingbird", package: "hummingbird"),
        ]),
        .testTarget(name: "LiquidHummingbirdTests", dependencies: [
            "LiquidHummingbird",
            .product(name: "Liquid", package: "Swift-Liquid"),
            .product(name: "Hummingbird", package: "hummingbird"),
            .product(name: "HummingbirdTesting", package: "hummingbird"),
        ], resources: [.copy("Fixtures")]),
    ],
    swiftLanguageModes: [.v6]
)
