import Foundation

/// Collection bundles shipped with this package as resources: the `GeologicSymbolsGeo`, `GeologicSymbolsFGDC` and
/// `GeologicSymbolsGMT` products. Each product's type names the folder that holds its `.geolsym` bundles.
public protocol BundledCollection {
    /// The folder of the collection's `.geolsym` bundles (one, or one per part).
    static var directory: URL { get }
}

extension BundledCollection {
    /// The collection's bundles, in name order.
    public static func bundles() throws -> [CollectionBundle] {
        try CollectionBundle.bundles(in: directory)
    }
}

extension CatalogSet {
    /// Every bundle of the given collections, in the order given (later collections may override earlier ones):
    /// `CatalogSet(collections: [GeoCollection.self, FGDCCollection.self])`.
    public convenience init(collections: [any BundledCollection.Type]) throws {
        try self.init(collections.flatMap { try $0.bundles() })
    }
}
