// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "iterator",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Iterator", targets: ["Iterator"]),

        .library(name: "Iterator Foundation Integration", targets: ["Iterator Foundation Integration"]),
        .library(name: "Iterator Test Support", targets: ["Iterator Test Support"]),
    ],
    traits: [
        .trait(name: "Empty", description: "Empty iterator conformance"),
        .trait(name: "Single", description: "Borrowed iteration of single values"),
        .trait(name: "Search", description: "Pattern search integration"),
        .trait(name: "Repetition", description: "Bounded execution integration"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/empty", branch: "main"),
        .package(url: "https://github.com/rule-codes/single", branch: "main"),
        .package(url: "https://github.com/rule-codes/repetition", branch: "main"),
        .package(url: "https://github.com/rule-codes/predicate", branch: "main", traits: [.trait(name: "Always", condition: .when(traits: ["Repetition"]))]),
        .package(url: "https://github.com/rule-codes/search", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/carrier",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/cardinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/either",
            branch: "main"
        ),
    ],
    targets: [
        .testTarget(
            name: "Iterator Selection Tests",
            dependencies: [
                .product(name: "Repetition", package: "repetition"),
                .target(name: "Iterator"),
                .product(name: "Search", package: "search"),
                .product(name: "Predicate", package: "predicate"),
                .product(name: "Either", package: "either"),
                .product(name: "Cardinal", package: "cardinal"),
            ]
        ),
        .target(
            name: "Iterator",
            dependencies: [
                .product(name: "Empty", package: "empty"),
                .product(name: "Single", package: "single"),
                .product(name: "Repetition", package: "repetition"),
                .product(name: "Search", package: "search"),
                .product(name: "Predicate", package: "predicate"),
                .product(name: "Either", package: "either"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Carrier", package: "carrier"),
            ],
            path: "Sources/Iterator"
        ),

        .target(
            name: "Iterator Foundation Integration",
            dependencies: [
                .target(name: "Iterator")
            ],
            path: "Sources/Iterator Foundation Integration"
        ),
        .target(
            name: "Iterator Test Support",
            dependencies: [
                .target(name: "Iterator")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Iterator Tests",
            dependencies: [
                .target(name: "Iterator"),
                .target(name: "Iterator Test Support"),
                .product(name: "Carrier", package: "carrier"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Either", package: "either"),
            ],
            path: "Tests/Iterator Tests"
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
