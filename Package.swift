// swift-tools-version: 6.5
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "TimetableGenerator",
    dependencies: [
        .package(url: "https://github.com/kyouko-taiga/DDKit.git", branch: "master"),
        .package(url: "https://github.com/apple/swift-argument-parser.git", from: "1.7.0"),
        .package(url: "https://github.com/wombat2k/FastCSV.git", from: "1.0.0")
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .executableTarget(
            name: "TimetableGenerator",
            dependencies: [
                "DDKit", 
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
                .product(name: "FastCSV", package: "FastCSV"),
            ],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
        .testTarget(
            name: "TimetableGeneratorTests",
            dependencies: ["TimetableGenerator"],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
    ]
)
