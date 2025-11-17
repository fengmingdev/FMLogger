// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "FMLogger",
    platforms: [
        .iOS(.v13),
        .macOS(.v10_15),
        .tvOS(.v13),
        .watchOS(.v6)
    ],
    products: [
        .library(
            name: "FMLogger",
            targets: ["FMLogger"]
        ),
        .library(
            name: "FMLoggerSecurity",
            targets: ["FMLoggerSecurity"]
        ),
        .executable(
            name: "FMLoggerDemo",
            targets: ["FMLoggerDemo"]
        )
    ],
    targets: [
        .target(
            name: "FMLogger",
            dependencies: [],
            path: "Sources/FMLogger"
        ),
        .target(
            name: "FMLoggerSecurity",
            dependencies: ["FMLogger"],
            path: "Sources/FMLoggerSecurity"
        ),
        .testTarget(
            name: "FMLoggerTests",
            dependencies: ["FMLogger", "FMLoggerSecurity"],
            path: "Tests/FMLoggerTests"
        ),
        .executableTarget(
            name: "FMLoggerDemo",
            dependencies: ["FMLogger", "FMLoggerSecurity"],
            path: "Examples/Demo"
        ),
        .executableTarget(
            name: "FileTest",
            dependencies: ["FMLogger", "FMLoggerSecurity"],
            path: "Examples/FileTest"
        )
    ]
)