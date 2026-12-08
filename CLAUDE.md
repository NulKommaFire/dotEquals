# CLAUDE.md

Orientation for AI agents (and humans) working on dotEquals. `README.md`
explains the design (worlds, motion, conversion) and how to edit the unit
catalogue; read it first. This file holds the facts and rules around it.

## Facts

- SwiftUI app, iOS 18+, Swift 5, SwiftUI lifecycle (`dotEqualsApp.swift`).
- Bundle ID `com.lmunck.dotEquals`, version 2.0 (build 7).
- Repository: `NulKommaFire/dotEquals`, default branch `master`.
- One active target: `dotEquals`. No test target, no shared scheme, no CI.
- The 2020 WatchKit folders are kept for reference and are not built (README,
  "Not in this version").

## Status

2.0 is a full rewrite of the 2020 app (PR #1, merged), followed by a layout
pass. Whether 2.0 is on the App Store is not recorded here. Record it in this
section when it ships.

## Verify a change

- **No Xcode on Linux.** A cloud session cannot build or run this app, and
  there is no CI to do it. Say so plainly and ask the owner to build.
- `ConversionChecks.run()` runs on every debug launch and prints its results:
  64 known conversions, a round trip for every unit, and dimension integrity.
  Any change to `Data/unitData.json`, `Data/categoryData.json` or
  `Factory/Converter.swift` must leave it all green.

## Rules

- **The catalogue is data, and a wrong factor is the worst bug.** Edit
  `unitData.json` as the README describes, add a known-value check in
  `Support/ConversionChecks.swift` for any new unit with a non-trivial factor,
  and keep exactly one base unit per dimension.
- **A world is a `WorldStyle` row** (plus a scene if it needs one). Don't
  special-case a world elsewhere.
- **One clock drives motion.** `MotionClock` holds the velocity; scene, number
  and haptics all read it. Don't add a second timer or animation source.
- **Reduce Motion holds scenes still** and must lose nothing else.
- **Target membership lives in `project.pbxproj`.** Prefer adding code to
  existing files when you can't open Xcode.
- New ideas not yet built (widget, Control Centre control, a new watch app) need
  an extension target; see the README before proposing one.
