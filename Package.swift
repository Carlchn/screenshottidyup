// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ShotShelf",
    defaultLocalization: "zh-Hans",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(name: "ShotShelfCore", targets: ["ShotShelfCore"]),
        .executable(name: "ShotShelf", targets: ["ShotShelf"])
    ],
    targets: [
        .target(
            name: "ShotShelfCore",
            path: "Sources/ShotShelfCore"
        ),
        .executableTarget(
            name: "ShotShelf",
            dependencies: ["ShotShelfCore"],
            path: "Sources/ShotShelf"
        ),
        .testTarget(
            name: "ShotShelfTests",
            dependencies: ["ShotShelfCore"],
            path: "Tests/ShotShelfTests"
        )
    ]
)
