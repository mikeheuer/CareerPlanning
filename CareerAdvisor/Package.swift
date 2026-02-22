// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CareerAdvisor",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "CareerAdvisor",
            targets: ["CareerAdvisor"]
        ),
    ],
    targets: [
        .target(
            name: "CareerAdvisor",
            path: "."
        ),
    ]
)
