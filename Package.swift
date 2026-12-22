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
        .package(url: "https://github.com/rule-codes/email", branch: "main"),
        .package(url: "https://github.com/rule-codes/kernel", branch: "main", traits: [.defaults, "RFC9562"]),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4122", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-1123", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-2045", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5322", branch: "main", traits: ["Coder"]),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6531", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/html",
            branch: "main",
            traits: [.trait(name: "CSS")]
        ),
        .package(url: "https://github.com/rule-codes/whatwg-html", branch: "main", traits: [.trait(name: "Render", condition: .when(traits: ["EmailHTMLRendering"]))]),
        .package(url: "https://github.com/rule-codes/css", branch: "main"),
        .package(url: "https://github.com/rule-codes/binary", branch: "main", traits: ["Serializer"]),
    ],
    targets: [
        .target(
            name: "Email HTML",
            dependencies: [
                .product(name: "Email", package: "email"),
                .product(name: "IETF RFC 2045", package: "ietf-rfc-2045"),
                .product(name: "IETF RFC 4122", package: "ietf-rfc-4122"),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322"),
                .product(name: "Kernel UUID", package: "kernel"),
                .product(name: "Binary", package: "binary"),
            ]
        ),
        .target(
            name: "Email HTML Rendering",
            dependencies: [
                .target(name: "Email HTML"),
                .product(name: "Email", package: "email", condition: .when(traits: ["EmailHTMLRendering"])),
                .product(name: "HTML", package: "html", condition: .when(traits: ["EmailHTMLRendering"])),
                .product(name: "HTML CSS", package: "html", condition: .when(traits: ["EmailHTMLRendering"])),
                .product(name: "WHATWG HTML Render", package: "whatwg-html", condition: .when(traits: ["EmailHTMLRendering"])),
                .product(name: "CSS Theming", package: "css", condition: .when(traits: ["EmailHTMLRendering"])),
            ]
        ),
        .testTarget(
            name: "Email HTML Tests",
            dependencies: [
                .target(name: "Email HTML"),
                .product(name: "Email", package: "email"),
                .product(name: "IETF RFC 1123", package: "ietf-rfc-1123"),
                .product(name: "IETF RFC 6531", package: "ietf-rfc-6531"),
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
