// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "lemmeread-summary-cli",
    platforms: [
        .macOS(.v14),
        .iOS(.v15)
    ],
    products: [
        .executable(name: "lemmeread-summary-cli", targets: ["lemmeread-summary-cli"]),
        .executable(name: "lemmeread-download-cli", targets: ["lemmeread-download-cli"]),
        .executable(name: "lemmeread-rest-api", targets: ["lemmeread-rest-api"]),
        .library(name: "LemmereadCore", targets: ["LemmereadCore"]),
    ],
    dependencies: [
        .package(url: "https://github.com/hummingbird-project/hummingbird.git", from: "2.0.0"),
        .package(url: "https://github.com/groue/GRDB.swift.git", from: "6.0.0"),
    ],
    targets: [
        .executableTarget(
            name: "lemmeread-summary-cli",
            dependencies: ["LemmereadCore"],
            path: "Sources/lemmeread-summary-cli"
        ),
        .executableTarget(
            name: "lemmeread-download-cli",
            dependencies: ["LemmereadCore"],
            path: "Sources/lemmeread-download-cli"
        ),
        .executableTarget(
            name: "lemmeread-rest-api",
            dependencies: [
                "LemmereadCore",
                .product(name: "Hummingbird", package: "hummingbird"),
                .product(name: "GRDB", package: "GRDB.swift"),
            ],
            path: "Sources/lemmeread-rest-api",
            exclude: ["Database/schema.sql"],
            swiftSettings: [.unsafeFlags(["-parse-as-library"])]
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
        .testTarget(
            name: "lemmeread-rest-apiTests",
            dependencies: ["lemmeread-rest-api"],
            path: "Tests/lemmeread-rest-apiTests"
        ),
        .target(
            name: "Lemmeread-iOS",
            dependencies: [],
            path: "Sources/Lemmeread-iOS",
            swiftSettings: [.unsafeFlags(["-parse-as-library"])]
        ),
        .testTarget(
            name: "Lemmeread-iOSTests",
            dependencies: ["Lemmeread-iOS"],
            path: "Tests/Lemmeread-iOSTests"
        ),
    ]
)
