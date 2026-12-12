// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "AdventOfCode2026",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "Day01", path: "Sources/Day01", exclude: ["input.txt"]),
        .executableTarget(name: "Day02", path: "Sources/Day02", exclude: ["input.txt"]),
        .executableTarget(name: "Day03", path: "Sources/Day03", exclude: ["input.txt"]),
        .executableTarget(name: "Day04", path: "Sources/Day04", exclude: ["input.txt"]),
        .executableTarget(name: "Day05", path: "Sources/Day05", exclude: ["input.txt"]),
        .executableTarget(name: "Day06", path: "Sources/Day06", exclude: ["input.txt"]),
        .executableTarget(name: "Day07", path: "Sources/Day07", exclude: ["input.txt"]),
        .executableTarget(name: "Day08", path: "Sources/Day08", exclude: ["input.txt"]),
        .executableTarget(name: "Day09", path: "Sources/Day09", exclude: ["input.txt"]),
        .executableTarget(name: "Day10", path: "Sources/Day10", exclude: ["input.txt"]),
        .executableTarget(name: "Day11", path: "Sources/Day11", exclude: ["input.txt"]),
        .executableTarget(name: "Day12", path: "Sources/Day12", exclude: ["input.txt"]),
        .testTarget(name: "Day01Tests", dependencies: ["Day01"], path: "Tests/Day01Tests"),
        .testTarget(name: "Day02Tests", dependencies: ["Day02"], path: "Tests/Day02Tests"),
        .testTarget(name: "Day03Tests", dependencies: ["Day03"], path: "Tests/Day03Tests"),
        .testTarget(name: "Day04Tests", dependencies: ["Day04"], path: "Tests/Day04Tests"),
        .testTarget(name: "Day05Tests", dependencies: ["Day05"], path: "Tests/Day05Tests"),
        .testTarget(name: "Day06Tests", dependencies: ["Day06"], path: "Tests/Day06Tests"),
        .testTarget(name: "Day07Tests", dependencies: ["Day07"], path: "Tests/Day07Tests"),
        .testTarget(name: "Day08Tests", dependencies: ["Day08"], path: "Tests/Day08Tests"),
        .testTarget(name: "Day09Tests", dependencies: ["Day09"], path: "Tests/Day09Tests"),
        .testTarget(name: "Day10Tests", dependencies: ["Day10"], path: "Tests/Day10Tests"),
        .testTarget(name: "Day11Tests", dependencies: ["Day11"], path: "Tests/Day11Tests"),
        .testTarget(name: "Day12Tests", dependencies: ["Day12"], path: "Tests/Day12Tests")
    ]
)
