# Store assets

Generators for the App Store **creative assets** — the artwork that appears
behind the product page and in search results. Each is a standalone Swift
script that renders a PNG with CoreGraphics; there is no Xcode target and
nothing here is part of the app build.

```bash
swiftc -O StoreAssets/header.swift -o /tmp/header && /tmp/header /tmp/header.png
swiftc -O StoreAssets/searchcard.swift -o /tmp/searchcard && /tmp/searchcard /tmp/search.png
```

Pass `--overlay` as a second argument to draw the art safe area in dashed red,
for checking that key artwork stays inside it.

## What they draw

One scene in both: the equals sign is the horizon. The emblem's two bars run
out of the dot and become the horizon lines of a sea at first light. The
palette is Sailing — `WorldStyle.all[0]` — and the emblem keeps the proportions
`DotView` uses, so the artwork and the app agree.

The colours are copied as literals from `dotEquals/Model/WorldStyle.swift`
(`ground`, `accent`, `dotFill`, `dotInk`). If that palette changes, change
them here too; nothing enforces it.

The two are not crops of each other. 21:9 is a tight band around the horizon,
so the header carries its weight horizontally. 3:2 has 1280px of sky and
1280px of sea, so the search card builds a vertical structure instead: dark
overhead, light at the horizon, darkening again into the near water.

### Why the search card has no swell bands

The header draws distant swell as filled crescent bands. That does not
transfer to 3:2. Perspective wants the bands compressed near the horizon, but
tight spacing caps how much each may undulate before it crosses its neighbour,
and a low-amplitude band drawn across 3840px is a straight line — the result
reads as ruled notebook paper. The two constraints are in direct conflict at
this aspect ratio, so the search card uses a sun road instead: the light's
broken reflection, widening toward the viewer, with no continuous line
anywhere. Both failure modes are commented at the code that fixes them.

## Specification

From [Apple's creative assets specifications][spec]. Images may not carry an
alpha channel, and both generators render with `noneSkipFirst` to guarantee it.

| Placement | Ratio | Resolution | Art safe area | Formats |
|---|---|---|---|---|
| Product page header | 21:9 | 3840 × 1646 | 1646 × 661 (x 1097, y 493) | `.png` |
| Search results | 3:2 | min 1920 × 1280, max 3840 × 2560 | max 2168 × 1030 (x 836, y 765) | `.jpeg`, `.jpg`, `.png` |

Both safe areas are centred on the canvas. Keep the emblem inside; atmospheric
art is meant to run to the edges.

Apple also accepts a single 16:9 universal asset (5244 × 2950, safe area
1402 × 962 at x 1921, y 660) in place of both. These are separate assets
instead, so each is composed for its own frame.

Creative assets are shown on iOS 27 / iPadOS 27 and later.

## Uploading

They go to App Store Connect through the undocumented `appAssetLibrary`
endpoints, not the version's screenshot sets: reserve an
`appAssetLibraryImages` with `category: CREATIVE_ASSETS`, PUT the upload
operations, commit with `{"uploaded": true}` **and no checksum**, then create
an `appAssetLibraryPlacements` of type `PRODUCT_PAGE_HEADER_ASSET` or
`APP_STORE_SEARCH_RESULTS_ASSET`. Apple derives the spec id from the pixel
dimensions.

[spec]: https://developer.apple.com/help/app-store-connect/reference/app-information/creative-assets-specifications
