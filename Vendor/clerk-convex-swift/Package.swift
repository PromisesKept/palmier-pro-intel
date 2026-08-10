// swift-tools-version: 5.10

import PackageDescription

let package = Package(
  name: "ClerkConvex",
  defaultLocalization: "en",
  platforms: [
    .iOS(.v17),
    .macOS("15.0"),
  ],
  products: [
    .library(name: "ClerkConvex", targets: ["ClerkConvex"]),
  ],
  dependencies: [
    .package(url: "https://github.com/clerk/clerk-ios.git", from: "1.0.0"),
    .package(path: "../convex-swift"),
  ],
  targets: [
    .target(
      name: "ClerkConvex",
      dependencies: [
        .product(name: "ClerkKit", package: "clerk-ios"),
        .product(name: "ConvexMobile", package: "convex-swift"),
      ],
      path: "Sources/ClerkKitConvex",
      swiftSettings: [
        .enableExperimentalFeature("StrictConcurrency"),
      ]
    ),
  ]
)
