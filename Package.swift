// swift-tools-version: 5.9
import PackageDescription

// GeologicSymbols is the reader and renderer (code only). Each collection's bundles are a product of their own, so
// an app takes only the data it ships. The bundles in Sources/GeologicSymbols<Collection>/Bundles are exported by
// geology-visualization-standard (`yarn swift-bundles`); don't edit them here.
let collections = ["GeologicSymbolsGeo", "GeologicSymbolsFGDC", "GeologicSymbolsGMT"]

let package = Package(
    name: "GeologicSymbols",
    platforms: [.iOS(.v15), .macOS(.v12)],
    products: [
        .library(name: "GeologicSymbols", targets: ["GeologicSymbols"]),
    ] + collections.map { .library(name: $0, targets: [$0]) },
    targets: [
        .target(name: "GeologicSymbols"),
        .executableTarget(name: "geologic-symbols-render", dependencies: ["GeologicSymbols"]),
        .testTarget(
            name: "GeologicSymbolsTests",
            dependencies: ["GeologicSymbols"] + collections.map { .target(name: $0) },
            resources: [.copy("Fixtures")]
        ),
    ] + collections.map {
        .target(name: $0, dependencies: ["GeologicSymbols"], resources: [.copy("Bundles")])
    }
)
