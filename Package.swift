// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "KipControllerTester",
    platforms: [
        .macOS("26.0")
    ],
    products: [
        .library(name: "KipControllerTesterCore", targets: ["KipControllerTesterCore"]),
        .library(name: "KipControllerTesterUI", targets: ["KipControllerTesterUI"])
    ],
    targets: [
        .target(
            name: "KipControllerTesterCore",
            path: "Sources/KipControllerTesterCore"
        ),
        .target(
            name: "KipControllerTesterUI",
            dependencies: ["KipControllerTesterCore"],
            path: "Sources/KipControllerTesterUI",
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "KipControllerTesterCoreTests",
            dependencies: ["KipControllerTesterCore"],
            path: "Tests/KipControllerTesterCoreTests"
        )
    ]
)
