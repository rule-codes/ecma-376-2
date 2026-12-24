// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ecma-376-2",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "ECMA 376-2", targets: ["ECMA 376-2"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ecma-376", branch: "main")
    ],
    targets: [
        .target(
            name: "ECMA 376-2",
            dependencies: [
                .product(name: "ECMA 376", package: "ecma-376")
            ]
        ),
        .testTarget(
            name: "ECMA 376-2 Tests",
            dependencies: [
                .target(name: "ECMA 376-2")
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
