import Foundation
import GeologicSymbols

/// The `gmt` collection: GMT's geologic patterns and symbols.
/// Check each bundle's licences (in `collection.json`, per item where they differ) before shipping.
public enum GMTCollection: BundledCollection {
    public static var directory: URL {
        guard let url = Bundle.module.url(forResource: "Bundles", withExtension: nil) else {
            fatalError("GeologicSymbolsGMT is missing its Bundles resource folder")
        }
        return url
    }
}
