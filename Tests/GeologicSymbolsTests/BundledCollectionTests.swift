import XCTest
import GeologicSymbols
import GeologicSymbolsFGDC
import GeologicSymbolsGMT
import GeologicSymbolsGeo

/// The collections shipped as products load, and their artwork is found in the resource bundles.
final class BundledCollectionTests: XCTestCase {
    func testEachProductShipsItsBundles() throws {
        XCTAssertEqual(try GeoCollection.bundles().map(\.directory?.lastPathComponent), ["geo.geolsym"])
        XCTAssertEqual(try FGDCCollection.bundles().map(\.directory?.lastPathComponent),
                       ["fgdc.column.geolsym", "fgdc.map.geolsym"])
        XCTAssertEqual(try GMTCollection.bundles().map(\.directory?.lastPathComponent), ["gmt.geolsym"])
    }

    func testDrawsFromBundledArtwork() throws {
        let symbols = try CatalogSet(collections: [GeoCollection.self, FGDCCollection.self, GMTCollection.self])
        XCTAssertEqual(symbols.resolve("geo:faults:thrust-fault")?.kind, .line)
        XCTAssertNotNil(symbols.styleImage("fgdc:607:#8b5a2b:#fff7e6"))
        XCTAssertNotNil(symbols.styleImage("geo:faults:thrust-fault/sawtooth:#231f20"))
        XCTAssertNotNil(symbols.lineImage("geo:folds:anticline+inferred"))
        XCTAssertFalse(symbols.list(prefix: "gmt").isEmpty)
    }
}
