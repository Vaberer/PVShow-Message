// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PVShow-Message",
    platforms: [
        .iOS(.v15),
        // The UI needs UIKit. macOS is listed only so that the platform-independent
        // message queue builds and is tested with `swift test` on a Mac.
        .macOS(.v12),
    ],
    products: [
        .library(name: "PVShow_Message", targets: ["PVShow_Message"]),
    ],
    targets: [
        .target(name: "PVShow_Message"),
        .testTarget(
            name: "PVShow_MessageTests",
            dependencies: ["PVShow_Message"]
        ),
    ],
    swiftLanguageModes: [.v6]
)
