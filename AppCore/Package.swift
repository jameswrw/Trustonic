// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "AppCore",
    products: [
        .library(name: "AppCore", targets: ["AppCore"])
    ],
    targets: [
        .target(name: "AppCore")
    ]
)
