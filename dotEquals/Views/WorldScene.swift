//
//  WorldScene.swift
//  dotEquals
//
//  The scenes themselves. Two archetypes do all the work: scenes that scroll
//  along an axis, and scenes that zoom through depth. Each one reads the same
//  three numbers from the clock — phase, depth and signed speed — so the whole
//  screen moves at the speed of the thumb, and backwards when the drag does.
//

import SwiftUI

enum WorldScene {

    static func draw(
        style: WorldStyle,
        phase: Double,
        depth: Double,
        speed: Double,
        flow: Double,
        /// The gap the two instrument scenes draw in, in this canvas's own
        /// coordinates: from where the world rail ends to where the readout
        /// begins. Anything else guesses at a fraction of the screen and gets
        /// it wrong on some device or text size. Zero and infinity mean not
        /// measured yet — the share card never measures, and uses the fallback.
        railBottom: Double,
        readoutTop: Double,
        context: inout GraphicsContext,
        size: CGSize
    ) {
        switch style.scene {
        case .swell: swell(style, phase, speed, &context, size)
        case .clouds: clouds(style, depth, speed, &context, size)
        case .stars: stars(style, depth, speed, flow, &context, size)
        case .simmer: simmer(style, phase, speed, &context, size, dense: false)
        case .foam: simmer(style, phase, speed, &context, size, dense: true)
        case .furrows: furrows(style, phase, speed, &context, size)
        case .grain: grain(style, phase, speed, railBottom, readoutTop, &context, size)
        case .rain: rain(style, phase, speed, flow, &context, size)
        case .lanes: lanes(style, phase, speed, &context, size)
        case .descent: descent(style, phase, speed, &context, size)
        case .vernier: vernier(style, phase, speed, railBottom, readoutTop, &context, size)
        }
    }

    // MARK: - Scrolling scenes

    /// Sailing. Bands of swell, the near ones faster and taller.
    private static func swell(
        _ style: WorldStyle, _ phase: Double, _ speed: Double,
        _ context: inout GraphicsContext, _ size: CGSize
    ) {
        let bands = 5
        for band in 0..<bands {
            let near = Double(band) / Double(bands - 1)
            let parallax = 0.45 + near * 2.3
            let baseY = size.height * (0.34 + near * 0.15)
            let amplitude = 5 + near * 9 + speed * near * 18
            let wavelength = 165 - near * 45
            let offset = phase * parallax

            var path = Path()
            var x = -12.0
            while x <= size.width + 12 {
                let y = baseY + sin((x + offset) / wavelength * 2 * .pi) * amplitude
                if x < -6 { path.move(to: CGPoint(x: x, y: y)) }
                else { path.addLine(to: CGPoint(x: x, y: y)) }
                x += 7
            }
            context.stroke(
                path,
                with: .color(style.ink.opacity(0.10 + near * 0.20)),
                lineWidth: 1 + near * 1.6
            )
            // A brass highlight on the nearest crest, the way low sun catches water.
            if band == bands - 1 {
                context.stroke(
                    path.offsetBy(dx: 0, dy: -2.5),
                    with: .color(style.accent.opacity(0.10 + speed * 0.2)),
                    lineWidth: 1
                )
            }
        }
    }

    /// Cooking and Brewing. Bubbles rising, and the heat under the pan.
    private static func simmer(
        _ style: WorldStyle, _ phase: Double, _ speed: Double,
        _ context: inout GraphicsContext, _ size: CGSize, dense: Bool
    ) {
        let motes = dense ? Motes.fine : Motes.bubbles
        let rate = dense ? 1.5 : 1.0
        for mote in motes {
            let parallax = 0.7 + mote.seed * 0.9
            let y = wrap(mote.y * size.height - phase * parallax * rate, size.height)
            let radius = (dense ? 1.4 : 3.0) + mote.radius * (dense ? 2.2 : 5.0)
            let x = mote.x * size.width + sin((y + mote.seed * 90) / 70) * 6
            let circle = Path(ellipseIn: CGRect(
                x: x - radius, y: y - radius, width: radius * 2, height: radius * 2
            ))
            context.stroke(
                circle,
                with: .color(style.ink.opacity(0.10 + mote.radius * 0.18)),
                lineWidth: 1
            )
        }

        if dense {
            // The foam cap sits where the pour settles.
            var cap = Path()
            let capY = size.height * 0.2
            var x = -8.0
            while x <= size.width + 8 {
                let y = capY + sin((x + phase * 0.6) / 48) * 5 + cos((x - phase * 0.3) / 31) * 3
                if x < -4 { cap.move(to: CGPoint(x: x, y: y)) }
                else { cap.addLine(to: CGPoint(x: x, y: y)) }
                x += 6
            }
            cap.addLine(to: CGPoint(x: size.width + 8, y: -20))
            cap.addLine(to: CGPoint(x: -8, y: -20))
            cap.closeSubpath()
            context.fill(cap, with: .color(.white.opacity(0.26 + speed * 0.14)))
        } else {
            let glow = Path(ellipseIn: CGRect(
                x: -size.width * 0.3, y: size.height * 0.72,
                width: size.width * 1.6, height: size.height * 0.5
            ))
            context.fill(glow, with: .color(style.accent.opacity(0.08 + speed * 0.18)))
        }
    }

    /// Farming. Furrows passing underneath, nearer rows moving faster.
    private static func furrows(
        _ style: WorldStyle, _ phase: Double, _ speed: Double,
        _ context: inout GraphicsContext, _ size: CGSize
    ) {
        let rows = 15
        for row in 0..<rows {
            let near = Double(row) / Double(rows - 1)
            let y = size.height * (0.40 + pow(near, 1.6) * 0.64)
            let parallax = 0.25 + near * 2.6
            let line = Path { path in
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
            }
            context.stroke(
                line,
                with: .color(style.ink.opacity(0.05 + near * 0.10)),
                lineWidth: 0.6 + near * 1.8
            )

            // Crop marks, so the ground reads as moving and not just striped.
            let spacing = 34 + near * 26
            var x = -spacing + wrap(phase * parallax, spacing)
            while x < size.width + spacing {
                let height = 2 + near * 7
                let mark = Path(roundedRect: CGRect(
                    x: x, y: y - height, width: 1.5 + near * 2, height: height
                ), cornerRadius: 1)
                context.fill(mark, with: .color(style.accent.opacity(0.10 + near * 0.26)))
                x += spacing
            }
        }
        _ = speed
    }

    /// Carpentry. Grain sliding sideways, a rule you could measure with, and
    /// sawdust that only appears when you are working fast.
    private static func grain(
        _ style: WorldStyle, _ phase: Double, _ speed: Double,
        _ railBottom: Double, _ readoutTop: Double,
        _ context: inout GraphicsContext, _ size: CGSize
    ) {
        // Grain.
        for index in 0..<8 {
            let base = Double(index) / 8 * size.width * 1.3 - size.width * 0.15
            let shift = wrap(phase * 0.35, size.width * 1.3)
            var path = Path()
            var y = -10.0
            while y <= size.height + 10 {
                let x = wrap(base + shift, size.width * 1.3) - size.width * 0.15
                    + sin((y + Double(index) * 57) / 130) * 22
                    + sin(y / 41) * 4
                if y < -5 { path.move(to: CGPoint(x: x, y: y)) }
                else { path.addLine(to: CGPoint(x: x, y: y)) }
                y += 9
            }
            context.stroke(
                path,
                with: .color(Color(hex: 0x3A2208).opacity(0.14)),
                lineWidth: index % 3 == 0 ? 3 : 1.4
            )
        }

        // The rule. Sixteenths, with a taller mark at the quarter and the inch.
        // It lies in the gap between the rail and the readout, shrinking to fit
        // and standing down altogether when large text closes the gap. It used
        // to sit at a fraction of the screen height, which overlapped the rail
        // in portrait and the fact panel in landscape. The fraction survives
        // only for the share card, which has neither to measure.
        let landscape = size.width > size.height
        let measured = railBottom > 0 && readoutTop < .greatestFiniteMagnitude
        // Landscape leaves about forty points between the rail and the numbers,
        // so the instrument keeps less air around it there.
        let margin = measured && readoutTop - railBottom < 60 ? 6.0 : 10.0
        let stripY = railBottom > 0
            ? railBottom + margin
            : size.height * (landscape ? 0.62 : 0.165)
        let preferred = landscape ? 36.0 : 50.0
        let stripHeight = measured
            ? min(preferred, readoutTop - stripY - margin)
            : preferred
        // Below this the rule is a smear rather than a scale, so it is better
        // left out: the grain behind it carries the world on its own.
        let showsRule = stripHeight >= 18
        if showsRule {
            context.fill(
                Path(CGRect(x: 0, y: stripY, width: size.width, height: stripHeight)),
                with: .color(Color(hex: 0xFFF6E4).opacity(0.9))
            )
            let sixteenth = 11.0
            var x = -sixteenth * 16 + wrap(phase, sixteenth * 16)
            var tick = 0
            while x < size.width + sixteenth * 16 {
                let isInch = tick % 16 == 0
                let isQuarter = tick % 4 == 0
                let full = isInch ? 26.0 : (isQuarter ? 16.0 : 9.0)
                let height = min(full, stripHeight - 6)
                let mark = Path(CGRect(
                    x: x, y: stripY + stripHeight - height,
                    width: isInch ? 2 : 1, height: height
                ))
                context.fill(mark, with: .color(Color(hex: 0x3E2814).opacity(isInch ? 0.85 : 0.55)))
                x += sixteenth
                tick += 1
            }
        }

        // Sawdust.
        if showsRule, speed > 0.04 {
            for mote in Motes.fine.prefix(26) {
                let y = stripY + stripHeight + 6 + mote.y * size.height * 0.5
                let px = wrap(mote.x * size.width - phase * 2.4, size.width)
                let radius = 0.8 + mote.radius * 1.8
                context.fill(
                    Path(ellipseIn: CGRect(x: px, y: y, width: radius * 2, height: radius * 2)),
                    with: .color(Color(hex: 0xFFE8C4).opacity(speed * (0.3 + mote.radius * 0.5)))
                )
            }
        }
    }

    /// Weather. Rain driven sideways by the wind, and sheets of gust behind it.
    private static func rain(
        _ style: WorldStyle, _ phase: Double, _ speed: Double, _ flow: Double,
        _ context: inout GraphicsContext, _ size: CGSize
    ) {
        for sheet in 0..<2 {
            let offset = wrap(phase * (0.5 + Double(sheet) * 0.4), size.width * 1.6)
            let band = Path(CGRect(
                x: -size.width * 0.3 + offset - size.width * 0.8,
                y: 0, width: size.width * 0.7, height: size.height
            ))
            context.fill(band, with: .color(.white.opacity(0.03 + speed * 0.04)))
        }

        let slant = 7 + abs(flow) * 26
        let direction: Double = flow < 0 ? -1 : 1
        for mote in Motes.rain {
            let parallax = 0.9 + mote.seed * 1.6
            let y = wrap(mote.y * (size.height + 120) + phase * parallax * 2.1, size.height + 120) - 60
            let x = wrap(mote.x * size.width + phase * parallax * direction, size.width + 80) - 40
            let length = 9 + mote.radius * 16 + speed * 22
            let drop = Path { path in
                path.move(to: CGPoint(x: x, y: y))
                path.addLine(to: CGPoint(x: x - slant * direction * 0.5, y: y + length))
            }
            context.stroke(
                drop,
                with: .color(style.ink.opacity(0.16 + mote.radius * 0.3)),
                lineWidth: 0.8 + mote.radius
            )
        }
    }

    /// Running. Lanes sweeping past, with a finish line that comes round.
    private static func lanes(
        _ style: WorldStyle, _ phase: Double, _ speed: Double,
        _ context: inout GraphicsContext, _ size: CGSize
    ) {
        let count = 7
        for lane in 0..<count {
            let near = Double(lane) / Double(count - 1)
            let y = size.height * (0.26 + near * 0.56)
            let line = Path { path in
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
            }
            context.stroke(line, with: .color(.white.opacity(0.10 + near * 0.12)), lineWidth: 1.4)

            let spacing = 92.0
            var x = -spacing + wrap(phase * (0.6 + near * 1.8), spacing)
            while x < size.width + spacing {
                let dash = Path(roundedRect: CGRect(x: x, y: y - 3, width: 30, height: 3),
                                cornerRadius: 1.5)
                context.fill(dash, with: .color(.white.opacity(0.13 + near * 0.2)))
                x += spacing
            }
        }

        // The finish, every 1,400 points of travel.
        let finishX = size.width + 40 - wrap(phase * 1.6, size.width + 1400)
        if finishX > -40, finishX < size.width + 40 {
            for step in 0..<9 {
                let y = size.height * 0.26 + Double(step) * size.height * 0.07
                let square = Path(CGRect(x: finishX + Double(step % 2) * 9, y: y, width: 9, height: 9))
                context.fill(square, with: .color(.white.opacity(0.5)))
            }
        }
        _ = (style, speed)
    }

    /// Diving. You go down, so everything else goes up: bubbles, haze, and the
    /// shafts of light from a surface getting further away.
    private static func descent(
        _ style: WorldStyle, _ phase: Double, _ speed: Double,
        _ context: inout GraphicsContext, _ size: CGSize
    ) {
        for shaft in 0..<4 {
            let sway = sin((phase + Double(shaft) * 300) / 420) * 34
            let topX = size.width * (0.12 + Double(shaft) * 0.26) + sway
            let wedge = Path { path in
                path.move(to: CGPoint(x: topX - 16, y: -20))
                path.addLine(to: CGPoint(x: topX + 16, y: -20))
                path.addLine(to: CGPoint(x: topX + 64, y: size.height * 0.8))
                path.addLine(to: CGPoint(x: topX - 44, y: size.height * 0.8))
                path.closeSubpath()
            }
            context.fill(wedge, with: .color(.white.opacity(0.045)))
        }

        for mote in Motes.bubbles {
            let parallax = 1.1 + mote.seed * 1.4
            let y = wrap(mote.y * size.height + phase * parallax * 1.4, size.height)
            let radius = 1.5 + mote.radius * 4.5
            let x = mote.x * size.width + sin((y + mote.seed * 120) / 48) * 9
            context.stroke(
                Path(ellipseIn: CGRect(x: x - radius, y: y - radius,
                                       width: radius * 2, height: radius * 2)),
                with: .color(style.accent.opacity(0.18 + mote.radius * 0.3)),
                lineWidth: 1
            )
        }

        for band in 0..<4 {
            let y = wrap(Double(band) / 4 * size.height + phase * 0.5, size.height)
            let haze = Path(CGRect(x: 0, y: y, width: size.width, height: 2))
            context.fill(haze, with: .color(.white.opacity(0.03 + speed * 0.05)))
        }
    }

    /// The Convert tab. A vernier scale sliding under a hairline — the most
    /// honest ornament a unit converter could have.
    private static func vernier(
        _ style: WorldStyle, _ phase: Double, _ speed: Double,
        _ railBottom: Double, _ readoutTop: Double,
        _ context: inout GraphicsContext, _ size: CGSize
    ) {
        // Faint graph paper, drifting slowly.
        let grid = 26.0
        var gx = wrap(phase * 0.3, grid) - grid
        while gx < size.width + grid {
            context.stroke(
                Path { path in
                    path.move(to: CGPoint(x: gx, y: 0))
                    path.addLine(to: CGPoint(x: gx, y: size.height))
                },
                with: .color(style.ink.opacity(0.045)), lineWidth: 0.5
            )
            gx += grid
        }
        var gy = 0.0
        while gy < size.height {
            context.stroke(
                Path { path in
                    path.move(to: CGPoint(x: 0, y: gy))
                    path.addLine(to: CGPoint(x: size.width, y: gy))
                },
                with: .color(style.ink.opacity(0.035)), lineWidth: 0.5
            )
            gy += grid
        }

        // The main scale and, under it, a vernier at nine tenths of the pitch.
        // The instrument lives in the same measured gap as the carpenter's rule.
        // Where the gap is shallow — landscape, or large text — it draws tighter
        // rather than dropping to a fraction of the height, which used to put it
        // through the fact panel.
        let measured = railBottom > 0 && readoutTop < .greatestFiniteMagnitude
        let margin = measured && readoutTop - railBottom < 60 ? 6.0 : 10.0
        let available = measured
            ? readoutTop - railBottom - margin * 2
            : Double.greatestFiniteMagnitude
        // The instrument grows to fill whatever gap it is given: full size at 76
        // points, down to a floor of 26 where the gap is shallow, as it is in
        // landscape. In between it is drawn proportionally, so it always fills
        // the gap rather than rattling around in it or spilling out.
        let floor = 26.0, full = 76.0
        let fit = min(1, max(0, (available - floor) / (full - floor)))
        let spacing = 11 + 19 * fit
        let majorTick = 9 + 11 * fit
        let minorTick = 5 + 5 * fit
        let hairlineTop = 3 + 7 * fit
        let hairlineTail = 3 + 13 * fit
        let instrument = hairlineTop + spacing + majorTick + hairlineTail
        // Below the floor it stops reading as a vernier, so it stands down and
        // leaves the graph paper to carry the tab on its own.
        guard available >= floor else { return }
        let mainY = railBottom > 0
            ? railBottom + margin + hairlineTop
            : size.height * (size.width > size.height ? 0.64 : 0.17)
        func scale(y: Double, pitch: Double, travel: Double, tall: Int, opacity: Double) {
            var x = wrap(travel, pitch * Double(tall)) - pitch * Double(tall)
            var index = 0
            while x < size.width + pitch * Double(tall) {
                let isMajor = index % tall == 0
                let height = isMajor ? majorTick : minorTick
                context.fill(
                    Path(CGRect(x: x, y: y, width: isMajor ? 1.6 : 1, height: height)),
                    with: .color(style.ink.opacity(isMajor ? opacity : opacity * 0.6))
                )
                x += pitch
                index += 1
            }
        }
        scale(y: mainY, pitch: 13, travel: phase, tall: 10, opacity: 0.5)
        scale(y: mainY + spacing, pitch: 13 * 0.9, travel: phase, tall: 10, opacity: 0.34)

        // The hairline the scale is read against. It reaches above the first
        // scale and below the second, so it sets the instrument's full height.
        let centre = size.width / 2
        context.fill(
            Path(
                CGRect(
                    x: centre - 0.75, y: mainY - hairlineTop,
                    width: 1.5, height: instrument
                )
            ),
            with: .color(style.accent.opacity(0.8 + speed * 0.2))
        )
    }

    // MARK: - Zoom-through scenes

    /// Flying. Cloud decks swelling past the camera and dropping below.
    private static func clouds(
        _ style: WorldStyle, _ depth: Double, _ speed: Double,
        _ context: inout GraphicsContext, _ size: CGSize
    ) {
        let centre = CGPoint(x: size.width * 0.5, y: size.height * 0.46)
        for layer in 0..<3 {
            let z = wrap(depth + Double(layer) / 3, 1)
            let scale = 0.55 + z * 2.5
            let fade = sin(.pi * z)
            guard fade > 0.02 else { continue }
            for blob in Motes.clouds {
                let x = centre.x + (blob.x - 0.5) * size.width * scale
                // Clouds live in a band around the horizon, not all over the sky.
                let y = centre.y + (blob.y - 0.5) * size.height * 0.55 * scale + z * 80
                let width = (26 + blob.radius * 54) * scale
                let height = width * 0.4
                // Two nested ellipses stand in for a blur we cannot afford to
                // run every frame.
                for ring in 0..<2 {
                    let grow = 1 + Double(ring) * 0.45
                    let rect = CGRect(
                        x: x - width * grow / 2, y: y - height * grow / 2,
                        width: width * grow, height: height * grow
                    )
                    context.fill(
                        Path(ellipseIn: rect),
                        with: .color(.white.opacity(fade * (0.10 - Double(ring) * 0.042)))
                    )
                }
            }
        }
        _ = (style, speed)
    }

    /// Space Travel. The starfield streams outward, and streaks at speed.
    private static func stars(
        _ style: WorldStyle, _ depth: Double, _ speed: Double, _ flow: Double,
        _ context: inout GraphicsContext, _ size: CGSize
    ) {
        let centre = CGPoint(x: size.width * 0.5, y: size.height * 0.46)
        for layer in 0..<3 {
            let z = wrap(depth + Double(layer) / 3, 1)
            let scale = 0.35 + z * 3.1
            let fade = min(1, 2.2 * (1 - z)) * min(1, z * 6)
            guard fade > 0.02 else { continue }
            for star in Motes.stars {
                let dx = (star.x - 0.5) * size.width
                let dy = (star.y - 0.5) * size.height
                let x = centre.x + dx * scale
                let y = centre.y + dy * scale
                guard x > -30, x < size.width + 30, y > -30, y < size.height + 30 else { continue }
                let radius = (0.5 + star.radius * 1.5) * (0.5 + z * 0.9)

                if speed > 0.07 {
                    // The streak points back along the way the star came, which
                    // flips when the drag flips.
                    let trail = scale - flow.sign * min(0.55, speed * 0.6)
                    let tailX = centre.x + dx * trail
                    let tailY = centre.y + dy * trail
                    context.stroke(
                        Path { path in
                            path.move(to: CGPoint(x: x, y: y))
                            path.addLine(to: CGPoint(x: tailX, y: tailY))
                        },
                        with: .color(style.ink.opacity(fade * 0.7)),
                        lineWidth: radius * 1.3
                    )
                } else {
                    context.fill(
                        Path(ellipseIn: CGRect(x: x - radius, y: y - radius,
                                               width: radius * 2, height: radius * 2)),
                        with: .color(style.ink.opacity(fade * 0.9))
                    )
                }
            }
        }

        // A bow glow that only shows when you are really moving.
        if speed > 0.1 {
            let glowSize = min(size.width, size.height) * 0.9
            context.fill(
                Path(ellipseIn: CGRect(
                    x: centre.x - glowSize / 2, y: centre.y - glowSize / 2,
                    width: glowSize, height: glowSize
                )),
                with: .radialGradient(
                    Gradient(colors: [style.accent.opacity(speed * 0.22), .clear]),
                    center: centre, startRadius: 0, endRadius: glowSize / 2
                )
            )
        }
    }

    // MARK: - Helpers

    static func wrap(_ value: Double, _ modulus: Double) -> Double {
        guard modulus > 0 else { return 0 }
        let remainder = value.truncatingRemainder(dividingBy: modulus)
        return remainder < 0 ? remainder + modulus : remainder
    }
}

private extension Double {
    /// +1 or -1, never 0, so a streak always has a direction.
    var sign: Double { self < 0 ? -1 : 1 }
}

/// Fixed, seeded layouts. Generating them once keeps every frame identical
/// except for the motion, which is the only thing that should change.
private struct Mote {
    let x: Double
    let y: Double
    let radius: Double
    let seed: Double
}

private enum Motes {
    static let bubbles = make(count: 34, seed: 0x5EED1)
    static let fine = make(count: 60, seed: 0xB33F5)
    static let rain = make(count: 80, seed: 0xA17B3)
    static let stars = make(count: 54, seed: 0x5742)
    static let clouds = make(count: 5, seed: 0xC10D)

    private static func make(count: Int, seed: UInt64) -> [Mote] {
        var state = seed | 1
        func next() -> Double {
            state ^= state << 13
            state ^= state >> 7
            state ^= state << 17
            return Double(state % 100_000) / 100_000
        }
        return (0..<count).map { _ in
            Mote(x: next(), y: next(), radius: next(), seed: next())
        }
    }
}
