// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "DashProtocol",
    platforms: [.iOS(.v17), .macOS(.v13)],
    products: [
        .library(name: "DashProtocol", targets: ["DashProtocol"]),
        .library(name: "RideCore", targets: ["RideCore"]),
    ],
    targets: [
        .target(name: "DashProtocol", path: "Sources/DashProtocol"),
        .testTarget(
            name: "DashProtocolTests",
            dependencies: ["DashProtocol"],
            path: "Tests/DashProtocolTests"
        ),
        .target(name: "RideCore", path: "Sources/RideCore"),
        .testTarget(
            name: "RideCoreTests",
            dependencies: ["RideCore"],
            path: "Tests/RideCoreTests"
        ),
    ]
)
