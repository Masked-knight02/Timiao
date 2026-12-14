// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Timiao",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "Timiao", targets: ["Timiao"])
    ],
    targets: [
        .executableTarget(
            name: "Timiao",
            resources: [
                .copy("Resources")
            ]
        )
    ]
)
