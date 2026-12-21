// swift-tools-version: 6.0
import PackageDescription

// SwiftPM autolinking support (react-native >= 0.87). CocoaPods users use AEPHtmlView.podspec.
let package = Package(
    name: "AEPHtmlView",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "AEPHtmlView", targets: ["AEPHtmlView"]),
    ],
    dependencies: [
        .package(name: "ReactNative", path: "../../../../xcframeworks"),
        .package(name: "React-GeneratedCode", path: "../../../ios"),
    ],
    targets: [
        .target(
            name: "AEPHtmlView",
            dependencies: [
                .product(name: "ReactHeaders", package: "ReactNative"),
                .product(name: "ReactNativeHeaders", package: "ReactNative"),
                .product(name: "ReactNativeDependenciesHeaders", package: "ReactNative"),
                .product(name: "ReactAppHeaders", package: "React-GeneratedCode"),
            ],
            path: "ios",
            publicHeadersPath: "."
        ),
    ]
)
