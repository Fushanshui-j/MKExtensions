// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "MKFoundation",
    platforms: [.iOS(.v16)],
    products: [.library(name: "MKFoundation", targets: ["MKFoundation"])],
    dependencies: [],
    targets: [
        .target(name: "MKFoundation", dependencies: [])
    ]
)
