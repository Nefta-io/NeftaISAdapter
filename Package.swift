// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "NeftaISAdapter",
    platforms: [
        .iOS(.v13)
    ],
    products: [
        .library(
            name: "NeftaISAdapter",
            targets: ["NeftaISAdapter"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/ironsource-mobile/LevelPlay-Swift-Package", "9.0.0"..<"10.0.0"),
    ],
    targets: [
        .target(
            name: "NeftaISAdapter",
            dependencies: [
                "NeftaSDK",
                .product(name: "UnityMediationSDK", package: "LevelPlay-Swift-Package")
            ],
            publicHeadersPath: "."
        ),
        .binaryTarget(
            name: "NeftaSDK",
            url: "https://github.com/Nefta-io/NeftaSDK-iOS/releases/download/REL_4.6.19/NeftaSDK.xcframework-4.6.19.zip",
            checksum: "3d4d45b7b3fe70da2367abfc98fdd0d6b9378673196b1d17a606981a7d12be38"
        )
    ]
)
