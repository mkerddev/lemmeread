// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "lemmeread-summary-cli",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "lemmeread-summary-cli", targets: ["lemmeread-summary-cli"]),
        .executable(name: "lemmeread-download-cli", targets: ["lemmeread-download-cli"]),
        .library(name: "LemmereadCore", targets: ["LemmereadCore"]),
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "lemmeread-summary-cli",
            dependencies: ["LemmereadCore"],
            path: "Sources/lemmeread-summary-cli"
        ),
        .executableTarget(
            name: "lemmeread-download-cli",
            dependencies: ["LemmereadCore"],
            path: "Sources/lemmeread-download-cli",
            exclude: ["README.md"]
        ),
        .target(
            name: "LemmereadCore",
            dependencies: [],
            path: "Sources/LemmereadCore"
        ),
        .testTarget(
            name: "LemmereadCoreTests",
            dependencies: ["LemmereadCore"],
            path: "Tests/LemmereadCoreTests"
        ),
    ]
)
