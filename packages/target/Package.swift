// swift-tools-version: 6.0
import PackageDescription

// Swift Package Manager support for React Native's SwiftPM autolinking
// (react-native >= 0.87, experimental). CocoaPods users are unaffected and keep
// using RCTAEPTarget.podspec. The ReactNative and React-GeneratedCode packages
// are resolved by the autolinker relative to
// build/generated/autolinking/libs/RCTAEPTarget in the app.
let package = Package(
    name: "RCTAEPTarget",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "RCTAEPTarget", targets: ["RCTAEPTarget"]),
    ],
    dependencies: [
        .package(name: "ReactNative", path: "../../../../xcframeworks"),
        .package(name: "React-GeneratedCode", path: "../../../ios"),
        .package(url: "https://github.com/adobe/aepsdk-target-ios.git", "5.0.0"..<"6.0.0"),
        .package(url: "https://github.com/adobe/aepsdk-core-ios.git", "5.0.0"..<"6.0.0"),
    ],
    targets: [
        .target(
            name: "RCTAEPTarget",
            dependencies: [
                .product(name: "ReactHeaders", package: "ReactNative"),
                .product(name: "ReactNativeHeaders", package: "ReactNative"),
                .product(name: "ReactNativeDependenciesHeaders", package: "ReactNative"),
                .product(name: "ReactAppHeaders", package: "React-GeneratedCode"),
                .product(name: "AEPTarget", package: "aepsdk-target-ios"),
                .product(name: "AEPCore", package: "aepsdk-core-ios"),
            ],
            path: "ios/src",
            publicHeadersPath: "."
        ),
    ]
)
