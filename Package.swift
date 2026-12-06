// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "TextPeek",
    platforms: [.macOS(.v12)],
    products: [
        .executable(name: "TextPeekApp", targets: ["TextPeekApp"]),
        .executable(name: "TextPeekPreview", targets: ["TextPeekPreview"]),
        .executable(name: "textpeek-render", targets: ["textpeek-render"]),
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-cmark.git", branch: "gfm"),
    ],
    targets: [
        .target(
            name: "TextPeekCore",
            dependencies: [
                .product(name: "cmark-gfm", package: "swift-cmark"),
                .product(name: "cmark-gfm-extensions", package: "swift-cmark"),
            ]
        ),
        // Quick Look preview extension (.appex). Entry point is NSExtensionMain.
        .executableTarget(
            name: "TextPeekPreview",
            dependencies: ["TextPeekCore"],
            linkerSettings: [
                .unsafeFlags(["-Xlinker", "-e", "-Xlinker", "_NSExtensionMain"]),
                .linkedFramework("QuickLookUI"),
                .linkedFramework("WebKit"),
            ]
        ),
        // Host app that carries the extension.
        .executableTarget(name: "TextPeekApp"),
        // CLI used for testing the renderer: textpeek-render <file> > out.html
        .executableTarget(name: "textpeek-render", dependencies: ["TextPeekCore"]),
    ]
)
