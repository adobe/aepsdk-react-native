// swift-tools-version: 6.0
import PackageDescription

// Swift Package Manager support for React Native's SwiftPM autolinking
// (react-native >= 0.87, experimental). CocoaPods users are unaffected and keep
// using RCTAEPCore.podspec. The ReactNative and React-GeneratedCode packages
// are resolved by the autolinker relative to
// build/generated/autolinking/libs/RCTAEPCore in the app.
//
// SwiftPM mode is New Architecture only, so this always builds the TurboModule
// path (USE_INTEROP_ROOT=0, RCT_NEW_ARCH_ENABLED=1); see RCTAEPCore.podspec.
let reactDefines: [CXXSetting] = [
    .define("USE_INTEROP_ROOT", to: "0"),
    .define("RCT_NEW_ARCH_ENABLED", to: "1"),
    .define("DEBUG", .when(configuration: .debug)),
    .define("NDEBUG", .when(configuration: .release)),
]

let package = Package(
    name: "RCTAEPCore",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "RCTAEPCore", targets: ["RCTAEPCore"]),
    ],
    dependencies: [
        .package(name: "ReactNative", path: "../../../../xcframeworks"),
        .package(name: "React-GeneratedCode", path: "../../../ios"),
        .package(url: "https://github.com/adobe/aepsdk-core-ios.git", "5.10.0"..<"6.0.0"),
    ],
    targets: [
        .target(
            name: "RCTAEPCore",
            dependencies: [
                .product(name: "ReactHeaders", package: "ReactNative"),
                .product(name: "ReactNativeHeaders", package: "ReactNative"),
                .product(name: "ReactNativeDependenciesHeaders", package: "ReactNative"),
                .product(name: "ReactAppHeaders", package: "React-GeneratedCode"),
                .product(name: "AEPCore", package: "aepsdk-core-ios"),
                .product(name: "AEPIdentity", package: "aepsdk-core-ios"),
                .product(name: "AEPLifecycle", package: "aepsdk-core-ios"),
                .product(name: "AEPServices", package: "aepsdk-core-ios"),
                .product(name: "AEPSignal", package: "aepsdk-core-ios"),
            ],
            path: "ios",
            sources: ["src"],
            publicHeadersPath: "src",
            cSettings: [
                .define("USE_INTEROP_ROOT", to: "0"),
                .define("RCT_NEW_ARCH_ENABLED", to: "1"),
            ],
            cxxSettings: reactDefines + [
                .headerSearchPath("."),
                // The ReactCommon prefix the codegen headers rely on.
                // -fmodule-name keeps the app's codegen headers (ReactAppHeaders)
                // textual; building them as a C++ module redefines React types.
                .unsafeFlags([
                    "-fmodule-name=ReactAppHeaders",
                    "-include", "RCTAEPCoreCppPrefix.h",
                ]),
            ]
        ),
    ],
    cxxLanguageStandard: .cxx20
)
