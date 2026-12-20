// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "MKExtensions",
    platforms: [.iOS(.v16)],
    products: [.library(name: "MKExtensions", targets: ["MKExtensions"])],
    dependencies: [],
    targets: [
        .target(name: "MKExtensions", dependencies: [], path: "MKExtensions/Classes")
    ]
)
