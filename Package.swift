// swift-tools-version: 5.5
import PackageDescription

let package = Package(
    name: "M170ControlCenter",
    platforms: [.macOS(.v11)],
    products: [
        .executable(name: "M170ControlCenter", targets: ["M170ControlCenter"])
    ],
    targets: [
        .executableTarget(
            name: "M170ControlCenter",
            path: "Sources/M170ControlCenter"
        )
    ]
)
