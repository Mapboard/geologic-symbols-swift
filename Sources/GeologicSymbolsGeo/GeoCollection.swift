import Foundation
import GeologicSymbols

/// The `geo` collection: curated lines (contacts, faults, folds, …) and their decoration glyphs.
/// Check each bundle's licences (in `collection.json`, per item where they differ) before shipping.
public enum GeoCollection: BundledCollection {
    public static var directory: URL {
        guard let url = Bundle.module.url(forResource: "Bundles", withExtension: nil) else {
            fatalError("GeologicSymbolsGeo is missing its Bundles resource folder")
        }
        return url
    }
}
