// swift-tools-version: 6.0
import PackageDescription

// Swift Package Manager support for React Native's SwiftPM autolinking
// (react-native >= 0.87, experimental). CocoaPods users are unaffected and keep
// using RCTAEPMessaging.podspec. The ReactNative and React-GeneratedCode packages
// are resolved by the autolinker relative to
// build/generated/autolinking/libs/RCTAEPMessaging in the app.
//
// SwiftPM cannot compile Swift and Objective-C in one target, so the module is
// split: the Swift implementation, and the .mm that registers it with React via
// RCT_EXTERN_MODULE. The dependency only runs ObjC -> Swift (the .mm needs the
// RCTAEPMessaging class symbol at link time), so there is no cycle.
let reactProducts: [Target.Dependency] = [
    .product(name: "ReactHeaders", package: "ReactNative"),
    .product(name: "ReactNativeHeaders", package: "ReactNative"),
    .product(name: "ReactNativeDependenciesHeaders", package: "ReactNative"),
    .product(name: "ReactAppHeaders", package: "React-GeneratedCode"),
]

let package = Package(
    name: "RCTAEPMessaging",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "RCTAEPMessaging", targets: ["RCTAEPMessaging", "RCTAEPMessagingSwift"]),
    ],
    dependencies: [
        .package(name: "ReactNative", path: "../../../../xcframeworks"),
        .package(name: "React-GeneratedCode", path: "../../../ios"),
        .package(url: "https://github.com/adobe/aepsdk-messaging-ios.git", "5.12.0"..<"6.0.0"),
        .package(url: "https://github.com/adobe/aepsdk-core-ios.git", "5.0.0"..<"6.0.0"),
    ],
    targets: [
        .target(
            name: "RCTAEPMessagingSwift",
            dependencies: reactProducts + [
                .product(name: "AEPMessaging", package: "aepsdk-messaging-ios"),
                .product(name: "AEPCore", package: "aepsdk-core-ios"),
                .product(name: "AEPServices", package: "aepsdk-core-ios"),
            ],
            path: "ios/src",
            sources: [
                "RCTAEPMessaging.swift",
                "RCTAEPMessagingConstants.swift",
                "RCTAEPMessagingDataBridge.swift",
            ]
        ),
        .target(
            name: "RCTAEPMessaging",
            dependencies: reactProducts + ["RCTAEPMessagingSwift"],
            path: "ios/src",
            sources: ["RCTAEPMessaging.mm"],
            publicHeadersPath: "."
        ),
    ],
    swiftLanguageModes: [.v5],
    cxxLanguageStandard: .cxx20
)
