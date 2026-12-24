// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "1024jp-GzipSwift",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Gzip", targets: ["Gzip"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-1950", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-1951", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-1952", branch: "main"),
    ],
    targets: [
        .target(
            name: "Gzip",
            dependencies: [
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 1950", package: "ietf-rfc-1950"),
                .product(name: "IETF RFC 1951", package: "ietf-rfc-1951"),
                .product(name: "IETF RFC 1952", package: "ietf-rfc-1952"),
            ]
        ),
        .testTarget(
            name: "GzipTests",
            dependencies: [
                .target(name: "Gzip")
            ],
            resources: [.copy("test.txt.gz")]
        ),
        .testTarget(
            name: "Gzip Adapter Tests",
            dependencies: [
                .target(name: "Gzip")
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro, .test].contains(target.type) {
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
