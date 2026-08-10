// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "ConvexIntelProbe",
    platforms: [.macOS(.v15)],
    dependencies: [
        .package(path: "../../Vendor/convex-swift"),
    ],
    targets: [
        .executableTarget(
            name: "ConvexIntelProbe",
            dependencies: [
                .product(name: "ConvexMobile", package: "convex-swift"),
            ]
        ),
    ]
)
