// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "bitset",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Bitset", targets: ["Bitset"])
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/cardinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ordinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/difference",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/iterator",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/random", branch: "main"),
    ],
    targets: [
        .target(
            name: "Bitset",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Ordinal", package: "ordinal"),
            ],
            path: "Sources/Bitset"
        ),

        .testTarget(
            name: "Bitset Tests",
            dependencies: [
                .product(name: "Iterator", package: "iterator"),
                .target(name: "Bitset"),
                .product(name: "Random", package: "random"),
            ],
            path: "Tests/Bitset Tests"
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
