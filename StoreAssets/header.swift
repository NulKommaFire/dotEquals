// Product page header for dotEquals — 21:9, 3840x1646, PNG, no alpha.
// Concept: the equals sign is the horizon. The emblem's two bars run out of
// the dot and become the horizon lines of a sea at first light. Palette is
// Sailing, world one, straight out of WorldStyle.swift.

import AppKit
import CoreGraphics
import Foundation

let W = 3840.0, H = 1646.0
let SAFE = CGRect(x: 1097, y: 493, width: 1646, height: 661)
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

// ---- water and sky: one vertical sweep through Sailing's ground ----
ctx.drawLinearGradient(
    grad([(ground0, 1), (ground1, 1), (ground2, 1)], [0, 0.52, 1]),
    start: CGPoint(x: 0, y: 0), end: CGPoint(x: 0, y: H), options: [])

// ---- swell: auxiliary atmosphere, carried off both edges ----
// Bands, not strokes: a line of even weight across 3840px reads as ruling,
// so each swell is a filled crescent that thickens and steepens as it nears.
for i in 0..<8 {
    let t = Double(i) / 7.0
    // Amplitude must stay well under the gap to the next band or they cross,
    // and the wavelength must fit several cycles into 3840px or each band
    // flattens into a diagonal scratch. Both were wrong the first time.
    let y = 1010.0 + pow(t, 1.25) * 740.0
    let amp = 16.0 + t * 40.0
    let wave = 1150.0 - t * 330.0
    let phase = Double(i) * 0.5
    let thick = 9.0 + t * 26.0
    let a = 0.085 * (1.0 - t * 0.2)
    var pts: [CGPoint] = []
    var x = -80.0
    while x <= W + 80 {
        pts.append(CGPoint(x: x, y: y + sin(x / wave + phase) * amp))
        x += 14
    }
    let p = CGMutablePath()
    p.move(to: pts[0])
    for q in pts.dropFirst() { p.addLine(to: q) }
    for q in pts.reversed() { p.addLine(to: CGPoint(x: q.x, y: q.y + thick)) }
    p.closeSubpath()
    ctx.addPath(p)
    ctx.setFillColor(rgb(accent, a))
    ctx.fillPath()
}

// ---- edges fall away, so the eye lands in the safe area ----
ctx.drawLinearGradient(
    grad([(ground2, 0.82), (ground2, 0), (ground2, 0), (ground2, 0.82)],
         [0, 0.26, 0.74, 1]),
    start: CGPoint(x: 0, y: 0), end: CGPoint(x: W, y: 0), options: [])

// ---- geometry of the emblem, in the app's own proportions ----
let D = 560.0
let c = CGPoint(x: W / 2, y: 823)
let barW = D / 1.9, barH = D / 7.5, barGap = D / 13, barR = D / 40
let stack = barH * 2 + barGap
let y1 = c.y - stack / 2 + barH / 2          // upper bar centre line
let y2 = c.y + stack / 2 - barH / 2          // lower bar centre line

// ---- first light behind the dot ----
ctx.drawRadialGradient(
    grad([(accent, 0.34), (accent, 0.10), (accent, 0)], [0, 0.42, 1]),
    startCenter: c, startRadius: 0, endCenter: c, endRadius: 1420,
    options: [])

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
let r = D / 2
// a seated shadow, rather than CGContext.setShadow under a flipped CTM
ctx.drawRadialGradient(
    grad([(0x000000, 0.42), (0x000000, 0.22), (0x000000, 0)], [0, 0.62, 1]),
    startCenter: CGPoint(x: c.x, y: c.y + 26), startRadius: r * 0.72,
    endCenter: CGPoint(x: c.x, y: c.y + 26), endRadius: r * 1.5, options: [])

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
    // At 560px the side and south points compete with the sign; in the app,
    // at 120pt, they do not. Hold north and let the rest recede.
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
    ctx.setLineWidth(6)
    ctx.setLineDash(phase: 0, lengths: [28, 18])
    ctx.stroke(SAFE)
    ctx.setLineDash(phase: 0, lengths: [])
}

guard let img = ctx.makeImage() else { exit(1) }
let rep = NSBitmapImageRep(cgImage: img)
guard let png = rep.representation(using: .png, properties: [:]) else { exit(1) }
try png.write(to: URL(fileURLWithPath: outPath))
print("\(outPath)  \(img.width)x\(img.height)  alpha=\(rep.hasAlpha)")
