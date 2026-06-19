// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MarkVault",
    platforms: [.macOS(.v13)],
    dependencies: [
        .package(url: "https://github.com/JohnSundell/Ink", from: "0.6.0")
    ],
    targets: [
        .executableTarget(
            name: "MarkVault",
            dependencies: [.product(name: "Ink", package: "Ink")],
            path: "MarkVault",
            swiftSettings: [.unsafeFlags(["-framework", "WebKit", "-framework", "AppKit"])]
        )
    ]
)
