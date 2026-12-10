// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "contramap",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [
        .library(name: "Contramap", targets: ["Contramap"]),
        .library(name: "Contramap Test Support", targets: ["Contramap Test Support"]),
    ],
    targets: [
        .target(name: "Contramap"),
        .target(
            name: "Contramap Test Support",
            dependencies: [.target(name: "Contramap")],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Contramap Tests",
            dependencies: [.target(name: "Contramap"), .target(name: "Contramap Test Support")],
            path: "Tests/Contramap Tests"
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
