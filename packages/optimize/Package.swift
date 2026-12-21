// swift-tools-version: 6.0
import PackageDescription

// Swift Package Manager support for React Native's SwiftPM autolinking
// (react-native >= 0.87, experimental). CocoaPods users are unaffected and keep
// using RCTAEPOptimize.podspec. The ReactNative and React-GeneratedCode packages
// are resolved by the autolinker relative to
// build/generated/autolinking/libs/RCTAEPOptimize in the app.
//
// SwiftPM mode is New Architecture only, so this always builds the TurboModule
// path (USE_INTEROP_ROOT=0, RCT_NEW_ARCH_ENABLED=1); see RCTAEPOptimize.podspec.
let reactDefines: [CXXSetting] = [
    .define("USE_INTEROP_ROOT", to: "0"),
    .define("RCT_NEW_ARCH_ENABLED", to: "1"),
    .define("DEBUG", .when(configuration: .debug)),
    .define("NDEBUG", .when(configuration: .release)),
]

let package = Package(
    name: "RCTAEPOptimize",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "RCTAEPOptimize", targets: ["RCTAEPOptimize"]),
    ],
    dependencies: [
        .package(name: "ReactNative", path: "../../../../xcframeworks"),
        .package(name: "React-GeneratedCode", path: "../../../ios"),
        .package(url: "https://github.com/adobe/aepsdk-optimize-ios.git", "5.0.0"..<"6.0.0"),
        .package(url: "https://github.com/adobe/aepsdk-core-ios.git", "5.0.0"..<"6.0.0"),
    ],
    targets: [
        .target(
            name: "RCTAEPOptimize",
            dependencies: [
                .product(name: "ReactHeaders", package: "ReactNative"),
                .product(name: "ReactNativeHeaders", package: "ReactNative"),
                .product(name: "ReactNativeDependenciesHeaders", package: "ReactNative"),
                .product(name: "ReactAppHeaders", package: "React-GeneratedCode"),
                .product(name: "AEPOptimize", package: "aepsdk-optimize-ios"),
                .product(name: "AEPServices", package: "aepsdk-core-ios"),
            ],
            path: "ios",
            sources: ["src/RCTAEPOptimize.mm"],
            publicHeadersPath: "src",
            cSettings: [
                .define("USE_INTEROP_ROOT", to: "0"),
                .define("RCT_NEW_ARCH_ENABLED", to: "1"),
            ],
            cxxSettings: reactDefines + [
                .headerSearchPath("."),
                // Mirrors OTHER_CPLUSPLUSFLAGS in the podspec: @import in .mm and
                // the ReactCommon prefix the codegen headers rely on.
                // -fmodule-name keeps the app's codegen headers (ReactAppHeaders)
                // textual; building them as a C++ module redefines React types.
                .unsafeFlags([
                    "-fcxx-modules",
                    "-fmodule-name=ReactAppHeaders",
                    "-include", "RCTAEPOptimizeCppPrefix.h",
                ]),
            ]
        ),
    ],
    cxxLanguageStandard: .cxx20
)
