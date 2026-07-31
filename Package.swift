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
        .executableTarget(
            name: "TermHere",
            dependencies: ["TermHereKit"]
        ),
        .testTarget(
            name: "TermHereKitTests",
            dependencies: ["TermHereKit"]
        )
    ],
    swiftLanguageModes: [.v5]
)
