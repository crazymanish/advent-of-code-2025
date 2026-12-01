// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "AdventOfCode2026",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "Day01", path: "Sources/Day01", exclude: ["input.txt"]),
        .executableTarget(name: "Day02", path: "Sources/Day02"),
        .testTarget(name: "Day01Tests", dependencies: ["Day01"], path: "Tests/Day01Tests")
    ]
)
