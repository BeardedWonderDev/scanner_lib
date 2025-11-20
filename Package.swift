// swift-tools-version:5.7
import PackageDescription

let package = Package(
    name: "InateckScanner",
    platforms: [
        .macOS(.v11),
        .iOS(.v13),
        .tvOS(.v13),
        .watchOS(.v6)
    ],
    products: [
        .library(name: "InateckScannerBLE", targets: ["InateckScannerBLE"]),
        .library(name: "InateckScannerCMD", targets: ["InateckScannerCMD"])
    ],
    targets: [
        .target(
            name: "CInateckScannerBLE",
            publicHeadersPath: "include",
            cSettings: [
                .define("SWIFT_PACKAGE")
            ],
            linkerSettings: [
                .linkedLibrary("inateck_scanner_ble")
            ]
        ),
        .target(
            name: "CInateckScannerCMD",
            publicHeadersPath: "include",
            cSettings: [
                .define("SWIFT_PACKAGE")
            ],
            linkerSettings: [
                .linkedLibrary("inateck_scanner_cmd")
            ]
        ),
        .target(
            name: "InateckScannerBLE",
            dependencies: ["CInateckScannerBLE"]
        ),
        .target(
            name: "InateckScannerCMD",
            dependencies: ["CInateckScannerCMD"]
        )
    ]
)
