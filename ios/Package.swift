// swift-tools-version: 5.9
//
// Package.swift for zego_uikit_prebuilt_call
// Enables Swift Package Manager integration on iOS as required by Flutter 3.44+.
// CocoaPods path is preserved via zego_uikit_prebuilt_call.podspec for backward compatibility.
//
// Reference: https://docs.flutter.dev/packages-and-plugins/swift-package-manager
//
import PackageDescription

let package = Package(
    name: "zego_uikit_prebuilt_call",
    platforms: [
        .iOS("13.0")
    ],
    products: [
        .library(name: "zego-uikit-prebuilt-call", targets: ["zego_uikit_prebuilt_call"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "zego_uikit_prebuilt_call",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            resources: [
                .process("Assets")
            ],
            cSettings: [
                .headerSearchPath("include/zego_uikit_prebuilt_call")
            ]
        )
    ]
)
