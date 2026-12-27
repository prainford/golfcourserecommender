// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "CourseCore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [.library(name: "CourseCore", targets: ["CourseCore"])],
    targets: [
        .target(name: "CourseCore"),
        .testTarget(name: "CourseCoreTests", dependencies: ["CourseCore"]),
    ]
)
