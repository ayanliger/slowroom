// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SlowroomCore",
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [.library(name: "SlowroomCore", targets: ["SlowroomCore"])],
    dependencies: [
        .package(
            url: "https://github.com/alexeichhorn/YouTubeKit.git",
            revision: "7618e15c0fe10c8b0aff86b7241cd90cbe447f35"
        )
    ],
    targets: [
        .target(name: "SlowroomCore", dependencies: ["YouTubeKit"]),
        .testTarget(name: "SlowroomCoreTests", dependencies: ["SlowroomCore"]),
        .executableTarget(name: "SourceProbe", dependencies: ["SlowroomCore"])
    ]
)
