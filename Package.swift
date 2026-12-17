// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "KiteDesk",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "KiteCore"),
        .executableTarget(name: "KiteDesk", dependencies: ["KiteCore"]),
        .testTarget(name: "KiteCoreTests", dependencies: ["KiteCore","KiteDesk"])
    ]
)
