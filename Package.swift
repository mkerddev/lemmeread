// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "readeo-cli",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "readeo-cli", targets: ["readeo-cli"]),
        .library(name: "ReadeoCore", targets: ["ReadeoCore"]),
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "readeo-cli",
            dependencies: ["ReadeoCore"]
        ),
        .target(
            name: "ReadeoCore",
            dependencies: []
        ),
        .testTarget(
            name: "ReadeoCoreTests",
            dependencies: ["ReadeoCore"]
        ),
    ]
)
