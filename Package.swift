// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "email-html",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Email HTML", targets: ["Email HTML"]),
        .library(name: "Email HTML Rendering", targets: ["Email HTML Rendering"]),
    ],
    traits: [
        .trait(name: "EmailHTMLRendering", description: "Email HTML Rendering and the dependencies only it needs")
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/email-standard",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/kernel", branch: "main", traits: [.defaults, "RFC9562"]),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4122", branch: "main"),
        .package(url: "https://github.com/rule-codes/emailaddress-standard", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-1123", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5322", branch: "main", traits: ["Coder"]),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6531", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/html",
            branch: "main",
            traits: [.trait(name: "CSS", condition: .when(traits: ["EmailHTMLRendering"]))]
        ),
        .package(
            url: "https://github.com/rule-codes/html-render",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/css", branch: "main"),
        .package(url: "https://github.com/rule-codes/binary", branch: "main", traits: ["Serializer"]),
        .package(url: "https://github.com/rule-codes/ascii", branch: "main", traits: ["Coder", "Parser", "Serializer"]),
        .package(url: "https://github.com/rule-codes/coder", branch: "main", traits: ["Carrier", "Map"]),
        .package(url: "https://github.com/rule-codes/ratio", branch: "main", traits: ["Bit", "Difference", "Ordinal"]),
        .package(url: "https://github.com/rule-codes/span", branch: "main", traits: ["Byte", "Iterator"]),
        .package(url: "https://github.com/rule-codes/finite", branch: "main", traits: ["Tagged"]),
        .package(url: "https://github.com/rule-codes/memory", branch: "main", traits: ["Cursor", "Lock", "Map", "Shared"]),
        .package(url: "https://github.com/rule-codes/affine", branch: "main", traits: ["Tagged", "Vector"]),
        .package(url: "https://github.com/rule-codes/collection", branch: "main", traits: ["Repetition", "Search"]),
        .package(url: "https://github.com/rule-codes/coordinate", branch: "main", traits: ["Tagged"]),
        .package(url: "https://github.com/rule-codes/cyclic", branch: "main", traits: ["Index", "Tagged"]),
        .package(url: "https://github.com/rule-codes/difference", branch: "main", traits: ["Tagged"]),
        .package(url: "https://github.com/rule-codes/displacement", branch: "main", traits: ["Tagged"]),
        .package(url: "https://github.com/rule-codes/formatter", branch: "main", traits: ["Conversions", "Number", "Radix", "Tagged"]),
        .package(url: "https://github.com/rule-codes/geometry", branch: "main", traits: ["Affine"]),
        .package(url: "https://github.com/rule-codes/iterator", branch: "main", traits: ["Repetition", "Search"]),
        .package(url: "https://github.com/rule-codes/memory-allocation", branch: "main", traits: ["MemoryAllocatorArena", "MemoryInline", "MemorySmall"]),
        .package(
            url: "https://github.com/rule-codes/parser",
            branch: "main",
            traits: ["Always", "Append", "Choice", "Either", "Iterator", "IteratorLeaves", "Map", "Optic", "Pair", "Predicate", "Product", "Repetition", "Skip"]
        ),
        .package(url: "https://github.com/rule-codes/point", branch: "main", traits: ["Affine", "Tagged"]),
        .package(url: "https://github.com/rule-codes/predicate", branch: "main", traits: ["Always"]),
        .package(url: "https://github.com/rule-codes/renderer", branch: "main"),
        .package(url: "https://github.com/rule-codes/serializer", branch: "main", traits: ["Always", "Byte", "Either", "Map", "Optic", "Pair", "Repetition"]),
        .package(url: "https://github.com/rule-codes/storage", branch: "main", traits: ["Generational", "Memory"]),
        .package(url: "https://github.com/rule-codes/text", branch: "main", traits: ["Byte", "Casing"]),
        .package(url: "https://github.com/rule-codes/time", branch: "main", traits: ["Affine"]),
        .package(url: "https://github.com/rule-codes/translation", branch: "main", traits: ["Affine"]),
        .package(url: "https://github.com/rule-codes/terminal", branch: "main", traits: ["Input"]),
    ],
    targets: [
        .target(
            name: "Email HTML",
            dependencies: [
                .product(name: "Email Standard", package: "email-standard"),
                .product(name: "RFC 4122", package: "ietf-rfc-4122"),
                .product(name: "RFC 5322", package: "ietf-rfc-5322"),
                .product(name: "UUIDs", package: "kernel"),
                .product(name: "Binary", package: "binary"),
            ]
        ),
        .target(
            name: "Email HTML Rendering",
            dependencies: [
                .product(name: "Email Standard", package: "email-standard"),
                .product(name: "HTML", package: "html", condition: .when(traits: ["EmailHTMLRendering"])),
                .product(name: "HTML CSS", package: "html", condition: .when(traits: ["EmailHTMLRendering"])),
                .product(name: "HTML Rendering Core", package: "html-render", condition: .when(traits: ["EmailHTMLRendering"])),
                .product(name: "CSS Theming", package: "css", condition: .when(traits: ["EmailHTMLRendering"])),
            ]
        ),
        .testTarget(
            name: "Email HTML Tests",
            dependencies: [
                .target(name: "Email HTML"),
                .product(name: "EmailAddress Standard", package: "emailaddress-standard"),
                .product(name: "RFC 1123", package: "ietf-rfc-1123"),
                .product(name: "RFC 6531", package: "ietf-rfc-6531"),
            ]
        ),
        .testTarget(
            name: "Email HTML Rendering Tests",
            dependencies: [
                .target(name: "Email HTML Rendering")
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    let ecosystem: [SwiftSetting] = [
        .strictMemorySafety(),
        .enableUpcomingFeature("ExistentialAny"),
        .enableUpcomingFeature("InternalImportsByDefault"),
        .enableUpcomingFeature("MemberImportVisibility"),
        .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
        .enableExperimentalFeature("Lifetimes"),
        .enableUpcomingFeature("InferIsolatedConformances"),
    ]

    let package: [SwiftSetting] = []

    target.swiftSettings = (target.swiftSettings ?? []) + ecosystem + package
}
