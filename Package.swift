// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "navigation",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Navigation", targets: ["Navigation"])
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/tagged",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/random", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Navigation",
            dependencies: [
                .product(name: "Tagged", package: "tagged")
            ],
            path: "Sources/Navigation"
        ),

        .testTarget(
            name: "Navigation Tests",
            dependencies: [
                .target(name: "Navigation"),
                .product(name: "Random", package: "random"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ],
            path: "Tests/Navigation Tests"
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
