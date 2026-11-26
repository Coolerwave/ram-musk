// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "ram-musk",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "ram-musk", targets: ["RamMusk"])
    ],
    targets: [
        .target(name: "RamMuskCore"),
        .executableTarget(
            name: "RamMusk",
            dependencies: ["RamMuskCore"]
        ),
        .testTarget(
            name: "RamMuskCoreTests",
            dependencies: ["RamMuskCore"]
        )
    ]
)
