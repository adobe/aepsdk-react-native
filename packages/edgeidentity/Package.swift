// swift-tools-version: 6.0
import PackageDescription

// Swift Package Manager support for React Native's SwiftPM autolinking
// (react-native >= 0.87, experimental). CocoaPods users are unaffected and keep
// using RCTAEPEdgeIdentity.podspec. The ReactNative and React-GeneratedCode packages
// are resolved by the autolinker relative to
// build/generated/autolinking/libs/RCTAEPEdgeIdentity in the app.
let package = Package(
    name: "RCTAEPEdgeIdentity",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "RCTAEPEdgeIdentity", targets: ["RCTAEPEdgeIdentity"]),
    ],
    dependencies: [
        .package(name: "ReactNative", path: "../../../../xcframeworks"),
        .package(name: "React-GeneratedCode", path: "../../../ios"),
        .package(url: "https://github.com/adobe/aepsdk-edgeidentity-ios.git", "5.0.0"..<"6.0.0"),
        .package(url: "https://github.com/adobe/aepsdk-core-ios.git", "5.0.0"..<"6.0.0"),
    ],
    targets: [
        .target(
            name: "RCTAEPEdgeIdentity",
            dependencies: [
                .product(name: "ReactHeaders", package: "ReactNative"),
                .product(name: "ReactNativeHeaders", package: "ReactNative"),
                .product(name: "ReactNativeDependenciesHeaders", package: "ReactNative"),
                .product(name: "ReactAppHeaders", package: "React-GeneratedCode"),
                .product(name: "AEPEdgeIdentity", package: "aepsdk-edgeidentity-ios"),
                .product(name: "AEPCore", package: "aepsdk-core-ios"),
            ],
            path: "ios/src",
            publicHeadersPath: "."
        ),
    ]
)
