// swift-tools-version: 6.0
import PackageDescription

// Swift Package Manager support for React Native's SwiftPM autolinking
// (react-native >= 0.87, experimental). CocoaPods users are unaffected and keep
// using RCTAEPEdgeConsent.podspec. The ReactNative and React-GeneratedCode packages
// are resolved by the autolinker relative to
// build/generated/autolinking/libs/RCTAEPEdgeConsent in the app.
let package = Package(
    name: "RCTAEPEdgeConsent",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "RCTAEPEdgeConsent", targets: ["RCTAEPEdgeConsent"]),
    ],
    dependencies: [
        .package(name: "ReactNative", path: "../../../../xcframeworks"),
        .package(name: "React-GeneratedCode", path: "../../../ios"),
        .package(url: "https://github.com/adobe/aepsdk-edgeconsent-ios.git", "5.0.0"..<"6.0.0"),
        .package(url: "https://github.com/adobe/aepsdk-core-ios.git", "5.0.0"..<"6.0.0"),
    ],
    targets: [
        .target(
            name: "RCTAEPEdgeConsent",
            dependencies: [
                .product(name: "ReactHeaders", package: "ReactNative"),
                .product(name: "ReactNativeHeaders", package: "ReactNative"),
                .product(name: "ReactNativeDependenciesHeaders", package: "ReactNative"),
                .product(name: "ReactAppHeaders", package: "React-GeneratedCode"),
                .product(name: "AEPEdgeConsent", package: "aepsdk-edgeconsent-ios"),
                .product(name: "AEPCore", package: "aepsdk-core-ios"),
            ],
            path: "ios/src",
            publicHeadersPath: "."
        ),
    ]
)
