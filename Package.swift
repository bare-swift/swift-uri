// swift-tools-version: 6.4
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

import PackageDescription

let package = Package(
    name: "swift-uri",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "URI", targets: ["URI"])
    ],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-docc-plugin.git", from: "1.4.0"),
        .package(url: "https://github.com/bare-swift/swift-bytes.git", from: "1.0.0"),
        .package(url: "https://github.com/bare-swift/swift-idna.git", from: "0.3.0")
    ],
    targets: [
        .target(
            name: "URI",
            dependencies: [
                .product(name: "Bytes", package: "swift-bytes"),
                .product(name: "IDNA", package: "swift-idna")
            ]
        ),
        .testTarget(
            name: "URITests",
            dependencies: ["URI"],
            resources: [.copy("../Vectors")]
        )
    ]
)
