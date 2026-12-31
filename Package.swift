// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "w3c-wsdl",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "W3C WSDL", targets: ["W3C WSDL"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/w3c-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/w3c-xml-schema-1", branch: "main"),
        .package(url: "https://github.com/rule-codes/w3c-xml-schema-2", branch: "main"),
        .package(url: "https://github.com/rule-codes/w3c-xml", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3987", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
    ],
    targets: [
        .target(
            name: "W3C WSDL",
            dependencies: [
                .product(name: "Product Macro", package: "product"),
                .product(name: "W3C", package: "w3c-publications"),
                .product(name: "W3C XML Schema 1", package: "w3c-xml-schema-1"),
                .product(name: "W3C XML Schema 2", package: "w3c-xml-schema-2"),
                .product(name: "W3C XML", package: "w3c-xml"),
                .product(name: "IETF RFC 3987", package: "ietf-rfc-3987"),
                .product(name: "Byte", package: "byte"),
            ]
        ),
        .testTarget(
            name: "W3C WSDL Tests",
            dependencies: [
                .target(name: "W3C WSDL"),
                .product(name: "Byte", package: "byte"),
                .product(name: "W3C XML", package: "w3c-xml"),
                .product(name: "W3C XML Schema 1", package: "w3c-xml-schema-1"),
                .product(name: "W3C XML Schema 2", package: "w3c-xml-schema-2"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
