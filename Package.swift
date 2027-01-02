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
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Iterator",
            dependencies: [
                .product(name: "Empty", package: "empty", condition: .when(traits: ["Empty"])),
                .product(name: "Single", package: "single", condition: .when(traits: ["Single"])),
                .product(name: "Repetition", package: "repetition", condition: .when(traits: ["Repetition"])),
                .product(name: "Search", package: "search", condition: .when(traits: ["Search"])),
                .product(name: "Predicate", package: "predicate", condition: .when(traits: ["Repetition"])),
                .product(name: "Either", package: "either"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Carrier", package: "carrier"),
            ],
            path: "Sources/Iterator"
        ),
        .target(
            name: "Iterator Test Support",
            dependencies: [
                .target(name: "Iterator"),
                .product(name: "Cardinal", package: "cardinal"),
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
                .product(name: "Cardinal Test Support", package: "cardinal", condition: .when(traits: ["Repetition"])),
                .product(name: "Either", package: "either"),
                .product(name: "Predicate", package: "predicate", condition: .when(traits: ["Repetition", "Search"])),
                .product(name: "Repetition", package: "repetition", condition: .when(traits: ["Repetition", "Search"])),
                .product(name: "Search", package: "search", condition: .when(traits: ["Repetition", "Search"])),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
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
