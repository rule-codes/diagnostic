// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "diagnostic",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "Diagnostic",
            targets: ["Diagnostic"]
        )
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/path",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/source",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/standard-library-extensions",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/text",
            branch: "main"
        ),
    ],
    targets: [
        .target(
            name: "Diagnostic",
            dependencies: [
                .product(name: "Path", package: "path"),
                .product(name: "Source", package: "source"),
                .product(name: "Standard Library Extensions", package: "standard-library-extensions"),
                .product(name: "Text", package: "text"),
            ]
        ),
        .testTarget(
            name: "Diagnostic Tests",
            dependencies: [
                .target(name: "Diagnostic"),
                .product(name: "Source", package: "source"),
                .product(name: "Text", package: "text"),
            ]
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
