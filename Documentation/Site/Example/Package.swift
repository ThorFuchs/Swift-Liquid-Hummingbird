// swift-tools-version: 6.4
// SPDX-License-Identifier: Apache-2.0
// The server on the website. The site build runs it against the documented release.
import PackageDescription

let package = Package(
    name: "Example",
    platforms: [.macOS(.v15)],
    dependencies: [
        .package(path: "../../.."),
        .package(url: "https://github.com/hummingbird-project/hummingbird.git", from: "2.29.0"),
    ],
    targets: [
        .executableTarget(name: "Server", dependencies: [
            .product(name: "LiquidHummingbird", package: "Swift-Liquid-Hummingbird"),
            .product(name: "Hummingbird", package: "hummingbird"),
        ]),
    ],
    swiftLanguageModes: [.v6]
)
