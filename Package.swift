// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "KnowledgeAnchorPoint",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "KnowledgeAnchorCore",
            targets: ["KnowledgeAnchorCore"]
        )
    ],
    targets: [
        .target(
            name: "KnowledgeAnchorCore",
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "KnowledgeAnchorCoreTests",
            dependencies: ["KnowledgeAnchorCore"]
        )
    ]
)
