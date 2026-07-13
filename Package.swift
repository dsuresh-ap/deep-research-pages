// swift-tools-version:6.0
import PackageDescription

// Stacks — an open archive of AI deep-research docs.
// Latest Vapor 4 stack (verified 2026-07): vapor 4.122, fluent 4.13,
// fluent-postgres-driver 2.12, leaf 4.5. Built with the Swift 6.3 toolchain but
// compiled in the Swift 5 language mode for now (fewer strict-concurrency
// papercuts while scaffolding); flip `swiftLanguageModes` to `.v6` later.
let package = Package(
    name: "stacks",
    platforms: [
        .macOS(.v13)
    ],
    dependencies: [
        .package(url: "https://github.com/vapor/vapor.git", from: "4.122.0"),
        .package(url: "https://github.com/vapor/fluent.git", from: "4.13.0"),
        .package(url: "https://github.com/vapor/fluent-postgres-driver.git", from: "2.12.0"),
        .package(url: "https://github.com/vapor/leaf.git", from: "4.5.2"),
    ],
    targets: [
        .executableTarget(
            name: "App",
            dependencies: [
                .product(name: "Vapor", package: "vapor"),
                .product(name: "Fluent", package: "fluent"),
                .product(name: "FluentPostgresDriver", package: "fluent-postgres-driver"),
                .product(name: "Leaf", package: "leaf"),
            ]
        ),
        .testTarget(
            name: "AppTests",
            dependencies: [
                .target(name: "App"),
                .product(name: "XCTVapor", package: "vapor"),
            ]
        ),
    ],
    swiftLanguageModes: [.v5]
)
