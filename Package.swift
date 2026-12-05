// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "MeshViewKit",
    platforms: [
        .macOS(.v15),
    ],
    products: [
        .library(
            name: "MeshViewKit",
            targets: ["MeshViewKit"]
        ),
    ],
    targets: [
        .target(
            name: "MeshViewKit"
        ),
        .testTarget(
            name: "MeshViewKitTests",
            dependencies: ["MeshViewKit"],
            resources: [.copy("Resources")]
        ),
    ],
    swiftLanguageModes: [.v6]
)
