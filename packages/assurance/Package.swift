// swift-tools-version: 6.0
import PackageDescription

// Swift Package Manager support for React Native's SwiftPM autolinking
// (react-native >= 0.87, experimental). CocoaPods users are unaffected and keep
// using RCTAEPAssurance.podspec. The ReactNative and React-GeneratedCode packages
// are resolved by the autolinker relative to
// build/generated/autolinking/libs/RCTAEPAssurance in the app.
let package = Package(
    name: "RCTAEPAssurance",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "RCTAEPAssurance", targets: ["RCTAEPAssurance"]),
    ],
    dependencies: [
        .package(name: "ReactNative", path: "../../../../xcframeworks"),
        .package(name: "React-GeneratedCode", path: "../../../ios"),
        .package(url: "https://github.com/adobe/aepsdk-assurance-ios.git", "5.0.0"..<"6.0.0"),
    ],
    targets: [
        .target(
            name: "RCTAEPAssurance",
            dependencies: [
                .product(name: "ReactHeaders", package: "ReactNative"),
                .product(name: "ReactNativeHeaders", package: "ReactNative"),
                .product(name: "ReactNativeDependenciesHeaders", package: "ReactNative"),
                .product(name: "ReactAppHeaders", package: "React-GeneratedCode"),
                .product(name: "AEPAssurance", package: "aepsdk-assurance-ios"),
            ],
            path: "ios/src",
            publicHeadersPath: "."
        ),
    ]
)
