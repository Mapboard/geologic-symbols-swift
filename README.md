# GeologicSymbols

Geologic map symbology for Apple platforms: reads symbol collections — FGDC fill patterns and point symbols, GMT's
patterns, and collections of your own — and draws them with CoreGraphics at any ink, background, weight and scale.
The Swift counterpart of the `@geologic` web packages, developed alongside the collections in
*geology-visualization-standard*, where this repository is a submodule.

Symbol data comes as **collection bundles**. The package ships the published collections as products of their own,
so an app takes only the data it uses, and can add bundles of its own.

## Install

Swift Package Manager, iOS 15 / macOS 12 or later:

```swift
.package(url: "https://github.com/Mapboard/geologic-symbols-swift.git", branch: "main")
```

and depend on the `GeologicSymbols` product, plus the collections the app ships:

| Product | Type | Bundles | Licence |
|---|---|---|---|
| `GeologicSymbolsGeo` | `GeoCollection` | `geo` (lines and their decoration glyphs) | CC0-1.0 |
| `GeologicSymbolsFGDC` | `FGDCCollection` | `fgdc.map`, `fgdc.column` | patterns CC0-1.0; point symbols GPL-3.0 (see below) |
| `GeologicSymbolsGMT` | `GMTCollection` | `gmt` | LGPL-3.0-or-later |

A product that no target depends on isn't built or shipped, though SwiftPM still downloads the whole repository.

## Collection bundles

A bundle is a directory, `<prefix>.geolsym/`, holding `collection.json` and one SVG per symbol under `patterns/` and
`glyphs/`. A collection may come in parts, `<prefix>.<part>.geolsym/`, which keep its prefix and are merged by
`CatalogSet`: FGDC is `fgdc.map` (map-unit patterns and point symbols) and `fgdc.column` (lithology patterns).

The bundles under `Sources/GeologicSymbols<Collection>/Bundles` are built and checked in geology-visualization-standard,
which exports them here; don't edit them in this repository:

```sh
yarn swift-bundles              # in geology-visualization-standard: export geo, fgdc, gmt, draw each, copy here
```

Each bundle's `collection.json` records the commit it was built from (`build`). Shipping data and reader together
pins each collection to the code that reads it. A bundle's `bundle_format` is checked on load; one newer than the
reader throws `CollectionBundleError.unsupportedFormat`.

Bundles of your own (a collection made for one map, say) load the same way, from any folder: add it to the app as a
folder reference, so the bundles keep their directory structure, and pass it to `CatalogSet(directory:)` or merge
its `CollectionBundle.bundles(in:)` with a product's `bundles()`.

Licences are recorded in each `collection.json`, per item where they differ. Check them before shipping: in the
FGDC bundle the fill patterns are CC0, but the point symbols come from a digitisation declared GPL-3.0 (the FGDC
artwork itself is public domain). The GMT bundle is LGPL-3.0-or-later.

## Use

```swift
import GeologicSymbols

import GeologicSymbolsFGDC
import GeologicSymbolsGeo

let symbols = try CatalogSet(collections: [GeoCollection.self, FGDCCollection.self])

symbols.resolve("fgdc:607")?.item.title         // "Pattern 607"
symbols.find("Sandstone", kind: .pattern)        // match a stored label

// A pattern tile: ink and background, line weight, size relative to nominal.
let tile = symbols.patternUIImage("fgdc:607", style: SymbolStyle(ink: UIColor.brown.cgColor,
                                                                 background: UIColor.white.cgColor))

// A glyph at its nominal size, in its own ink (FGDC fold symbols are magenta).
let fold = symbols.glyphUIImage("fgdc:5.11.1")
```

### Map styles

Map libraries ask for images they lack by id. `styleImage(_:)` answers ids in the form the web packages use,
`prefix:name[:ink[:background]][:weight=…][:scale=…]` — so a style can name `fgdc:607:#8b5a2b:#fff7e6` and
the tile is drawn on first request. With the Mapbox Maps SDK (v11; a sketch):

```swift
mapView.mapboxMap.onStyleImageMissing.observe { [weak mapView] event in
    guard let mapView, let image = symbols.styleImage(event.imageId, scale: UIScreen.main.scale) else { return }
    try? mapView.mapboxMap.addImage(UIImage(cgImage: image, scale: UIScreen.main.scale, orientation: .up),
                                    id: event.imageId)
}
```

Fill patterns cannot be recoloured on the GPU, so each ink × background combination is its own image. Single-ink
glyphs can be one image drawn white and added with `sdf: true`, then coloured per feature with `icon-color`.

### Lines

Line items (the `geo` collection's faults, folds, contacts, …) are drawn from layers of strokes and glyphs placed
along the line. Modifiers in the id choose the location state and the query mark, and `side` puts decorations left
of travel instead of right (the right-hand rule):

```swift
// A preview for a picker or legend, along a gently bending sample line.
let preview = symbols.lineImage("geo:faults:thrust-fault+inferred", size: CGSize(width: 96, height: 24))

// Along any path, in a y-down context; colour, weight and FGDC's drawing option are style.
symbols.drawLine("geo:folds:anticline+questionable", along: points, in: context, side: -1,
                 style: LineStyle(unitsPerMM: 4))
```

For map styles, each placed glyph is a part image: `geo:faults:thrust-fault/sawtooth:#231f20` from
`styleImage(_:)`, and `…:flip` for the reflected image, which a feature with `side` -1 uses.

## What it draws

Bundles hold artwork restricted to the **pattern and glyph contracts** of the collection format, which is what
lets this package draw without an SVG library: `g`, `path` (every command), `rect`, `circle`, `ellipse`, `line`,
`polyline` and `polygon`; transforms; fill, stroke, width, caps, joins, dashes and fill rule; rectangular clips.
`currentColor` is the ink. `#ffffff` is a knock-out, drawn in the background colour, or cleared when there is no
background. Full-colour patterns and `multicolor` glyphs keep their colours.

Ids follow the collection format's addressing:
`collection [":" group] ":" item ("+" modifier)* ["/" part] (":" style)*`. `CatalogSet` follows aliases and
overrides between collections as the web `CatalogSet` does.

## Development

```sh
swift test                      # use Xcode's toolchain: `xcrun swift test`
swift run geologic-symbols-render <bundle> <out-dir> 128      # every item to PNG, for comparison
```

Test fixtures are small hand-written bundles. Rendering of the published bundles is checked against `rsvg-convert`
from the parent repository.

## License

The code is MIT. The collection bundles (`Sources/GeologicSymbols<Collection>/Bundles`) are not covered by the
MIT licence: each carries its own, recorded in its `collection.json` and per item where they differ.
