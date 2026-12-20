// swift-tools-version: 6.4
// SPDX-License-Identifier: Apache-2.0
import PackageDescription

let package = Package(
    name: "LiquidHummingbirdExample",
    platforms: [.macOS(.v15)],
    dependencies: [
        .package(path: "../.."),
        .package(url: "https://github.com/hummingbird-project/hummingbird.git", from: "2.29.0"),
    ],
    targets: [
        .executableTarget(name: "LiquidHummingbirdExample", dependencies: [
            .product(name: "LiquidHummingbird", package: "Swift-Liquid-Hummingbird"),
            .product(name: "Hummingbird", package: "hummingbird"),
        ]),
    ],
    swiftLanguageModes: [.v6]
)
