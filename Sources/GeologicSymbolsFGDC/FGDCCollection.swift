import Foundation
import GeologicSymbols

/// The `fgdc` collection (FGDC-STD-013-2006) in its two parts: `fgdc.map` (map-unit patterns and point symbols) and
/// `fgdc.column` (lithology patterns).
/// Check each bundle's licences (in `collection.json`, per item where they differ) before shipping.
public enum FGDCCollection: BundledCollection {
    public static var directory: URL {
        guard let url = Bundle.module.url(forResource: "Bundles", withExtension: nil) else {
            fatalError("GeologicSymbolsFGDC is missing its Bundles resource folder")
        }
        return url
    }
}
