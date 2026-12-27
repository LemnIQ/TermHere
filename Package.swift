// swift-tools-version: 6.1

import PackageDescription

let package = Package(
    name: "TermHere",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(name: "TermHereKit", targets: ["TermHereKit"]),
        .executable(name: "TermHere", targets: ["TermHere"])
    ],
    targets: [
        .target(
            name: "TermHereKit"
        ),
        .target(
            name: "FinderAlias",
            linkerSettings: [.linkedFramework("CoreServices")]
        ),
        .executableTarget(
            name: "TermHere",
            dependencies: ["TermHereKit", "FinderAlias"]
        ),
        .testTarget(
            name: "TermHereTests",
            dependencies: ["TermHere"]
        ),
        .testTarget(
            name: "TermHereKitTests",
            dependencies: ["TermHereKit"]
        )
    ],
    swiftLanguageModes: [.v5]
)
