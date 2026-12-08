# dotEquals

A unit converter that cares where units come from.

There is no shortage of unit converters. What this one has is **worlds** — each
activity is a place with its own ground, light and motion — a **dot you drag**
that moves the world at the speed of your thumb, and a **fact** under every
unit explaining where it came from.

- iOS 18 and later, SwiftUI
- 247 units across 22 dimensions and 10 worlds
- 169 units carry a written fact; the rest state their own definition

## How it works

**Worlds.** Sailing, Diving, Flying, Space Travel, Weather, Running, Cooking,
Brewing, Farming and Carpentry. Each one is a `WorldStyle`: a palette, an SF
Symbol, a face for the dot, a scene, a voice for its facts, and the conversion
it opens on. Adding a world is adding a row to that registry plus, if it needs
one, a new scene.

**Motion.** `MotionClock` holds a single signed velocity. The drag writes it,
`WorldBackdrop` integrates it into a phase sixty times a second, and the scene,
the number and the haptic detents all read the same figure — so they coast to
rest together, and running the drag backwards runs the world backwards. Two
archetypes cover every world: scenes that scroll along an axis and scenes that
zoom through depth. Reduce Motion holds them still and loses nothing else.

**The dot.** While you drag, the whole dot (disc, face and equals sign as one
piece) tilts in 3D toward your thumb and slides a little after it, on an
elastic leash along the axis the drag committed to; let go and it springs flat.
Both are view effects inside the gesture, so they never change the distance
the number reads. Reduce Motion keeps the slide, leaves the dot flat and drops
the bounce.

**Conversion.** Every unit turns its own value into its dimension's base unit
and back:

```
base  = (value + offset) × factor      // linear and temperature
base  = factor / value                 // inverse, as in fuel efficiency
base  = factor × value^exponent        // power law, as in Beaufort
```

Two steps convert anything to anything in the same dimension, which is what
replaced the per-unit branch tree the 2020 version used for temperature.

## Layout

```
dotEquals/
  Data/        unitData.json, categoryData.json — the catalogue and its facts
  Model/       Unit, Category, WorldStyle, MotionClock
  Factory/     Converter, UnitCatalog, AppModel
  Views/       ConverterScreen, WorldBackdrop, WorldScene, DotView, …
  Support/     NumberFormat, ConversionChecks
  Intents/     ConvertUnitIntent — Siri, Spotlight and Shortcuts
```

## Checks

The project has no test target. `ConversionChecks.run()` fires on every debug
launch and prints to the console: 64 known conversions with their expected
values, a round trip through the base unit for all 247 units, and a check that
every unit's dimension exists. A wrong factor is the one bug a converter cannot
survive, and the 2020 data shipped with several — all 22 SI prefixes were
stored inverted, and fuel efficiency was being converted linearly when the
relationship is reciprocal.

## Editing the catalogue

`unitData.json` is the source of truth. Each unit needs an `id`, a `dimension`
that exists in `categoryData.json`, a `factor` relative to that dimension's base
unit, and a `conversionType` of `Linear`, `Temperature`, `Inverse` or `Power`.
Optional: `offset`, `exponent`, `activity` (comma-separated world names),
`inputView: "Fraction"` for kitchen measures, and `description` — the fact.
Every dimension needs exactly one unit with `baseunit: true`.

## Not in this version

The 2020 WatchKit app is still in the repository (`dotEquals WatchKit App`,
`dotEquals WatchKit Extension`) but is not part of the build: its product types
were removed from Xcode, and its sources target an architecture this version no
longer has. A watchOS app would be a new single-target app.

There is no widget or Control Centre control yet; those need an extension
target. The App Intent gives Siri, Spotlight and Shortcuts the whole catalogue
without one.
