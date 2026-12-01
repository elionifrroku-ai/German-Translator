// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "GermanTranslatorCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v13)
    ],
    products: [
        .library(name: "GermanTranslatorCore", targets: ["GermanTranslatorCore"])
    ],
    targets: [
        .target(
            name: "GermanTranslatorCore",
            path: "GermanTranslator/Core"
        ),
        .testTarget(
            name: "GermanTranslatorCoreTests",
            dependencies: ["GermanTranslatorCore"],
            path: "GermanTranslatorTests"
        )
    ]
)
