# CLAUDE.md

Orientation for AI agents (and humans) working on dotEquals. `README.md`
explains the design (worlds, motion, conversion) and how to edit the unit
catalogue; read it first. This file holds the facts and rules around it.

## Facts

- SwiftUI app, iOS 18+, Swift 5, SwiftUI lifecycle (`dotEqualsApp.swift`).
- Bundle ID `com.lmunck.dotEquals`, version 2.0 (build 7).
- Repository: `NulKommaFire/dotEquals`, default branch `master`.
- One active target: `dotEquals`. No test target and no shared scheme.
- CI: `.github/workflows/build.yml` builds for the iOS Simulator (unsigned) on
  every PR and push to `master`, and lists Swift warnings. It does not run the app.
- The 2020 WatchKit folders are kept for reference and are not built (README,
  "Not in this version").

## Status

App Store ID `1497032384`, seller Anders Munck, copyright NulKommaFire.
The live version is **1.01** (18 March 2020, after 1.0 on 4 March 2020): iOS
13.2+, with the Apple Watch app.

**2.0 has not been released.** It is a full rewrite of the 2020 app (PR #1,
merged 2026-11-29), followed by a layout pass. Checked against the public
listing on 2026-12-08. The public listing cannot show an unreleased version
record, so whether a 2.0 record exists in App Store Connect is not known here.

Shipping 2.0 as an update **removes the watch app** from every 1.01 user and
raises the minimum to iOS 18. Both are the owner's call before submitting.
Update this section when 2.0 ships.

## Verify a change

- **No Xcode on Linux.** A cloud session cannot build or run this app. Push to
  a PR and read the Build check before calling a change done. CI does not
  replace running the app: say so, and ask the owner to try it on a device.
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
