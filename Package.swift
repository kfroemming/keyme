// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "KeyMe",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "KeyMeCore",
            targets: ["KeyMeCore"]
        ),
        .executable(
            name: "KeyMe",
            targets: ["KeyMe"]
        )
    ],
    targets: [
        .target(
            name: "KeyMeCore",
            path: "Sources/KeyMeCore"
        ),
        .executableTarget(
            name: "KeyMe",
            dependencies: ["KeyMeCore"],
            path: "Sources/KeyMe"
        ),
        .testTarget(
            name: "KeyMeCoreTests",
            dependencies: ["KeyMeCore"],
            path: "Tests/KeyMeCoreTests"
        )
    ]
)
