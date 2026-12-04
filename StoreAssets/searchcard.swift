// Search results asset for dotEquals — 3:2, 3840x2560, PNG, no alpha.
// Same world as the product page header: the equals sign is the horizon, the
// emblem's bars run out of the dot and become the horizon lines of a sea at
// first light. Palette is Sailing, world one, straight out of WorldStyle.swift.
//
// The header is 21:9 — effectively a tight crop through the horizon. At 3:2
// there is 1280px of sky and 1280px of sea, so the vertical structure is built
// rather than stretched: dark overhead, light at the horizon, darkening again
// into the foreground water. That also puts the darkest values at the top and
// bottom edges, which is what Apple's auxiliary art area wants.

import AppKit
import CoreGraphics
import Foundation

let W = 3840.0, H = 2560.0
let SAFE = CGRect(x: 836, y: 765, width: 2168, height: 1030)
let overlay = CommandLine.arguments.contains("--overlay")
let outPath = CommandLine.arguments[1]

func rgb(_ hex: UInt32, _ a: Double = 1) -> CGColor {
    CGColor(srgbRed: Double((hex >> 16) & 0xff) / 255,
            green: Double((hex >> 8) & 0xff) / 255,
            blue: Double(hex & 0xff) / 255, alpha: a)
}

// WorldStyle.all[0] — Sailing
let ground0: UInt32 = 0x1D5E72, ground1: UInt32 = 0x0A2234, ground2: UInt32 = 0x05151F
let accent: UInt32 = 0xE8B870, dotFill: UInt32 = 0x0E3448, dotInk: UInt32 = 0xFFFFFF

let cs = CGColorSpace(name: CGColorSpace.sRGB)!
guard let ctx = CGContext(
    data: nil, width: Int(W), height: Int(H), bitsPerComponent: 8,
    bytesPerRow: 0, space: cs,
    bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue)
else { exit(1) }
ctx.interpolationQuality = .high
ctx.setAllowsAntialiasing(true)
// Work in top-left coordinates, the same frame Apple quotes the safe area in.
ctx.translateBy(x: 0, y: H)
ctx.scaleBy(x: 1, y: -1)

func grad(_ stops: [(UInt32, Double)], _ locs: [CGFloat]) -> CGGradient {
    CGGradient(colorsSpace: cs,
               colors: stops.map { rgb($0.0, $0.1) } as CFArray,
               locations: locs)!
}

// ---- geometry of the emblem, in the app's own proportions ----
let D = 780.0
let c = CGPoint(x: W / 2, y: 1280)           // centre of the safe area
let r = D / 2
let barW = D / 1.9, barH = D / 7.5, barGap = D / 13, barR = D / 40
let stack = barH * 2 + barGap
let y1 = c.y - stack / 2 + barH / 2          // upper bar centre line
let y2 = c.y + stack / 2 - barH / 2          // lower bar centre line

// ---- sky and sea: dark overhead, first light at the horizon, dark again near ----
ctx.drawLinearGradient(
    grad([(ground2, 1), (ground1, 1), (ground0, 1), (ground1, 1), (ground2, 1)],
         [0, 0.26, 0.50, 0.78, 1]),
    start: CGPoint(x: 0, y: 0), end: CGPoint(x: 0, y: H), options: [])

// ---- a few stars, high up, fading as the sky nears the light ----
// Seeded, so the asset is reproducible. Many small and faint, a handful
// bright with a bloom: an even scatter of equal dots reads as sensor dust.
var seed: UInt64 = 0x9E3779B97F4A7C15
func rnd() -> Double {
    seed = seed &* 6364136223846793005 &+ 1442695040888963407
    return Double((seed >> 11) & 0xFFFFFFF) / Double(0xFFFFFFF)
}
func mix(_ a: UInt32, _ b: UInt32, _ k: Double) -> UInt32 {
    var out: UInt32 = 0
    for s in [16, 8, 0] {
        let av = Double((a >> UInt32(s)) & 0xff), bv = Double((b >> UInt32(s)) & 0xff)
        out |= UInt32(av + (bv - av) * k) << UInt32(s)
    }
    return out
}
for i in 0..<72 {
    let x = rnd() * W
    let v = pow(rnd(), 1.9)                  // bias high into the sky
    let y = 50.0 + v * 760.0
    let fade = pow(1.0 - v, 1.3)
    let bright = i % 9 == 0                  // a few carry the sky
    let sr = bright ? 4.5 + rnd() * 3.5 : 2.0 + rnd() * 2.5
    let a = (bright ? 0.55 + rnd() * 0.28 : 0.12 + rnd() * 0.18) * fade
    let tint = mix(dotInk, accent, rnd() * 0.5)
    if bright {
        ctx.drawRadialGradient(
            grad([(tint, a * 0.34), (tint, a * 0.09), (tint, 0)], [0, 0.4, 1]),
            startCenter: CGPoint(x: x, y: y), startRadius: 0,
            endCenter: CGPoint(x: x, y: y), endRadius: sr * 5, options: [])
    }
    ctx.setFillColor(rgb(tint, a))
    ctx.fillEllipse(in: CGRect(x: x - sr, y: y - sr, width: sr * 2, height: sr * 2))
}

// ---- the sun road: the light's reflection, broken by the swell ----
// Not swell bands. A band of even weight drawn across 3840px reads as ruling,
// and at 3:2 the amplitude that would break that up is more than the gap to
// the next band, so they cross. Broken glitter gives the water its texture
// with no continuous line anywhere, and it widens toward the viewer.
for i in 0..<36 {
    let t = Double(i) / 35.0
    let y = c.y + 110.0 + pow(t, 1.45) * 1210.0
    let spread = 165.0 + pow(t, 0.78) * 1180.0
    let dashH = 5.0 + pow(t, 1.2) * 27.0
    let tint = mix(0xFFF0D8, accent, min(1.0, t * 2.2))
    let n = 3 + Int(t * 9)
    for _ in 0..<n {
        let u = rnd() * 2 - 1
        let x = c.x + u * spread
        let len = (38.0 + rnd() * 200.0) * (0.45 + t)
        let jy = y + (rnd() - 0.5) * dashH * 2.6
        let a = (0.26 + rnd() * 0.40)
            * (1.0 - pow(t, 1.6) * 0.62)      // the far road holds, the near settles
            * (1.0 - abs(u) * 0.55)           // brightest down the middle
        let h = dashH * (0.6 + rnd() * 0.8)
        ctx.addPath(CGPath(roundedRect:
            CGRect(x: x - len / 2, y: jy - h / 2, width: len, height: h),
            cornerWidth: h / 2, cornerHeight: h / 2, transform: nil))
        ctx.setFillColor(rgb(tint, a))
        ctx.fillPath()
    }
}

// ---- edges fall away, so the eye lands in the safe area ----
// The safe area runs 0.218 to 0.782 of the width here, wider than the
// header's, so the falloff has to clear out sooner.
ctx.drawLinearGradient(
    grad([(ground2, 0.80), (ground2, 0), (ground2, 0), (ground2, 0.80)],
         [0, 0.19, 0.81, 1]),
    start: CGPoint(x: 0, y: 0), end: CGPoint(x: W, y: 0), options: [])

// ---- first light, spread along the horizon ----
// A circle of glow around the dot shows its own edge. Dawn light runs
// sideways, so the bloom is scaled wide and given a longer falloff.
ctx.saveGState()
ctx.translateBy(x: c.x, y: c.y)
ctx.scaleBy(x: 2.4, y: 1.0)
ctx.translateBy(x: -c.x, y: -c.y)
ctx.drawRadialGradient(
    grad([(accent, 0.30), (accent, 0.17), (accent, 0.06), (accent, 0.015), (accent, 0)],
         [0, 0.28, 0.55, 0.8, 1]),
    startCenter: c, startRadius: 0, endCenter: c, endRadius: 1060, options: [])
ctx.restoreGState()

// ---- the two bars, run out to the full width as horizons ----
// A soft band carries the weight; a bright core inside it carries the light.
// Without the core the band reads as a muddy stripe rather than lit water.
for y in [y1, y2] {
    ctx.saveGState()
    ctx.clip(to: CGRect(x: 0, y: y - barH / 2, width: W, height: barH))
    ctx.drawLinearGradient(
        grad([(accent, 0), (accent, 0.30), (accent, 0.62), (accent, 0.30), (accent, 0)],
             [0, 0.34, 0.5, 0.66, 1]),
        start: CGPoint(x: 0, y: 0), end: CGPoint(x: W, y: 0), options: [])
    ctx.restoreGState()

    ctx.saveGState()
    ctx.clip(to: CGRect(x: 0, y: y - barH * 0.17, width: W, height: barH * 0.34))
    ctx.drawLinearGradient(
        grad([(accent, 0), (accent, 0.55), (0xFFF0D8, 1.0), (accent, 0.55), (accent, 0)],
             [0, 0.33, 0.5, 0.67, 1]),
        start: CGPoint(x: 0, y: 0), end: CGPoint(x: W, y: 0), options: [])
    ctx.restoreGState()
}

// ---- the dot sits on the horizon ----
// a seated shadow, flattened onto the water; CGContext.setShadow is no use
// under a flipped CTM, and a round one reads as a grey blob
ctx.saveGState()
ctx.translateBy(x: c.x, y: c.y + 30)
ctx.scaleBy(x: 1.25, y: 0.42)
ctx.translateBy(x: -c.x, y: -(c.y + 30))
ctx.drawRadialGradient(
    grad([(0x000000, 0.34), (0x000000, 0.16), (0x000000, 0)], [0, 0.55, 1]),
    startCenter: CGPoint(x: c.x, y: c.y + 30), startRadius: r * 0.5,
    endCenter: CGPoint(x: c.x, y: c.y + 30), endRadius: r * 1.7, options: [])
ctx.restoreGState()

let disc = CGRect(x: c.x - r, y: c.y - r, width: D, height: D)
ctx.setFillColor(rgb(dotFill))
ctx.fillEllipse(in: disc)

// compass rose: Sailing's face, faint, behind the sign
ctx.setStrokeColor(rgb(accent, 0.35))
ctx.setLineWidth(D / 140)
ctx.strokeEllipse(in: disc.insetBy(dx: D / 2 - D * 0.38, dy: D / 2 - D * 0.38))
for index in 0..<4 {
    let angle = Double(index) * .pi / 2
    let reach = D * (index == 0 ? 0.44 : 0.40)
    let tip = CGPoint(x: c.x + cos(angle - .pi / 2) * reach,
                      y: c.y + sin(angle - .pi / 2) * reach)
    let left = CGPoint(x: c.x + cos(angle - .pi / 2 - 0.35) * D * 0.1,
                       y: c.y + sin(angle - .pi / 2 - 0.35) * D * 0.1)
    let right = CGPoint(x: c.x + cos(angle - .pi / 2 + 0.35) * D * 0.1,
                        y: c.y + sin(angle - .pi / 2 + 0.35) * D * 0.1)
    let kite = CGMutablePath()
    kite.move(to: tip); kite.addLine(to: left); kite.addLine(to: right)
    kite.closeSubpath()
    ctx.addPath(kite)
    // The side and south points compete with the sign at this size; in the
    // app, at 120pt, they do not. Hold north and let the rest recede.
    ctx.setFillColor(rgb(accent, index == 0 ? 0.92 : 0.22))
    ctx.fillPath()
}

// the ring
ctx.setStrokeColor(rgb(accent, 0.85))
ctx.setLineWidth(D / 80)
ctx.strokeEllipse(in: disc.insetBy(dx: D / 160, dy: D / 160))

// the sign itself, white inside the dot exactly as the app draws it
for y in [y1, y2] {
    let bar = CGPath(roundedRect: CGRect(x: c.x - barW / 2, y: y - barH / 2,
                                         width: barW, height: barH),
                     cornerWidth: barR, cornerHeight: barR, transform: nil)
    ctx.addPath(bar)
    ctx.setFillColor(rgb(dotInk))
    ctx.fillPath()
}

if overlay {
    ctx.setStrokeColor(rgb(0xFF2D55, 0.95))
    ctx.setLineWidth(8)
    ctx.setLineDash(phase: 0, lengths: [34, 22])
    ctx.stroke(SAFE)
    ctx.setLineDash(phase: 0, lengths: [])
}

guard let img = ctx.makeImage() else { exit(1) }
let rep = NSBitmapImageRep(cgImage: img)
guard let png = rep.representation(using: .png, properties: [:]) else { exit(1) }
try png.write(to: URL(fileURLWithPath: outPath))
print("\(outPath)  \(img.width)x\(img.height)  alpha=\(rep.hasAlpha)")
