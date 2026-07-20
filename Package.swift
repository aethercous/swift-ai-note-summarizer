// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "NoteSummarizer",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "NoteSummarizer",
            path: "Sources/NoteSummarizer"
        )
    ]
)
