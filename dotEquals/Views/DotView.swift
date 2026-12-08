//
//  DotView.swift
//  dotEquals
//
//  The equals sign is the only control on the screen, so it had better feel
//  like an object. It carries the world's face, turns or leans with the drag,
//  tilts toward the thumb as one piece and springs flat when let go,
//  and ticks once per step of the unit you are changing.
//

import SwiftUI

struct DotView: View {

    let style: WorldStyle
    let clock: MotionClock
    let diameter: CGFloat
    /// Drag reports the translation so far and the current velocity, both as
    /// vectors: the model decides which axis the gesture is on.
    let onDrag: (CGSize, CGSize) -> Void
    let onDragEnd: () -> Void
    let onTap: () -> Void
    let onDoubleTap: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var isDragging = false
    /// How far the thumb is pulling the dot, after the leash has taken its share.
    @State private var pull: CGSize = .zero
    /// The axis the pull keeps to once the drag has picked one, matching the
    /// model's own lock, so the dot only ever moves the way the number does.
    @State private var pullAxis: Axis?

    /// The thumb's travel at which the dot stops following and starts resisting.
    private var leash: CGFloat { diameter * 0.25 }
    /// How far the dot tilts at the end of the leash, in degrees.
    private let maxTilt: Double = 24
    /// How far the dot slides at the end of the leash, as a share of the pull.
    private let slide: CGFloat = 0.35
    /// The same distance the model waits before it commits to an axis.
    private let axisLockDistance: CGFloat = 10

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: scenePhase != .active)) { _ in
            ZStack {
                Circle()
                    .fill(style.dotFill)
                    .overlay(Circle().strokeBorder(style.accent.opacity(0.85), lineWidth: 1.5))
                    .shadow(color: .black.opacity(0.28), radius: 10, y: 4)

                Canvas { context, size in
                    DotFacePainter.draw(
                        face: style.face,
                        style: style,
                        phase: clock.phase,
                        speed: clock.speed,
                        context: &context,
                        size: size
                    )
                }
                .rotationEffect(.degrees(rotation))

                // The logo itself. Whatever the world, the dot is an equals sign.
                VStack(spacing: diameter / 13) {
                    bar
                    bar
                }
            }
            .frame(width: diameter, height: diameter)
        }
        // Disc, face and sign tilt and slide as one piece. Both effects sit
        // inside the gesture's view, so the dot moves but the space the drag
        // is measured in does not: the pull cannot feed back into the number.
        .rotation3DEffect(
            .degrees(tilt),
            axis: tiltAxis,
            perspective: 0.6
        )
        .offset(x: pull.width * slide, y: pull.height * slide)
        .scaleEffect(isDragging ? 0.93 : 1)
        .animation(.interactiveSpring(duration: 0.25), value: isDragging)
        .animation(pullAnimation, value: pull)
        .contentShape(Circle())
        .gesture(
            DragGesture(minimumDistance: 2)
                .onChanged { gesture in
                    isDragging = true
                    pull = pulled(by: gesture.translation)
                    onDrag(gesture.translation, gesture.velocity)
                }
                .onEnded { _ in
                    isDragging = false
                    pull = .zero
                    pullAxis = nil
                    onDragEnd()
                }
        )
        .onTapGesture(count: 2) { onDoubleTap() }
        .onTapGesture { onTap() }
        .accessibilityElement()
        .accessibilityLabel("Value dial")
        .accessibilityHint("Drag sideways for fine steps or up and down for coarse ones. Double tap to swap the units, or tap to type a value.")
        .accessibilityAddTraits(.isButton)
    }

    private var bar: some View {
        RoundedRectangle(cornerRadius: diameter / 40, style: .continuous)
            .fill(style.dotInk)
            .frame(width: diameter / 1.9, height: diameter / 7.5)
    }

    /// While held, the dot tracks the thumb closely; let go, it snaps home
    /// with one small overshoot. Reduce Motion drops the bounce.
    private var pullAnimation: Animation {
        if isDragging { return .interactiveSpring(response: 0.12, dampingFraction: 0.86) }
        return reduceMotion ? .easeOut(duration: 0.2) : .spring(response: 0.38, dampingFraction: 0.55)
    }

    /// The face turns to look where the thumb is going, like a ball rolled
    /// under it: the leading edge drops away, the trailing edge lifts.
    /// Reduce Motion keeps the slide and leaves the dot flat.
    private var tilt: Double {
        guard !reduceMotion else { return 0 }
        let reach = Double(hypot(pull.width, pull.height) / leash)
        return min(1, reach) * maxTilt
    }

    /// At right angles to the pull. Never the zero vector, which has no direction.
    private var tiltAxis: (x: CGFloat, y: CGFloat, z: CGFloat) {
        pull == .zero ? (x: 0, y: 1, z: 0) : (x: -pull.height, y: pull.width, z: 0)
    }

    /// The thumb's translation through the leash: about two thirds of it at
    /// first, then harder and harder, never past `leash`. Before
    /// the drag has picked an axis it follows freely; after, only along it.
    private func pulled(by translation: CGSize) -> CGSize {
        if pullAxis == nil,
           max(abs(translation.width), abs(translation.height)) >= axisLockDistance {
            pullAxis = abs(translation.width) >= abs(translation.height) ? .horizontal : .vertical
        }
        let width = pullAxis == .vertical ? 0 : stretched(translation.width)
        let height = pullAxis == .horizontal ? 0 : stretched(translation.height)
        return CGSize(width: width, height: height)
    }

    private func stretched(_ distance: CGFloat) -> CGFloat {
        let magnitude = abs(distance)
        let resisted = leash * (1 - 1 / (magnitude * 0.7 / leash + 1))
        return distance < 0 ? -resisted : resisted
    }

    /// Spinning faces keep the world's rhythm; banking faces lean into the drag.
    private var rotation: Double {
        guard !reduceMotion else { return 0 }
        if style.face.spins { return clock.phase * 0.35 }
        if style.face.banks { return max(-16, min(16, clock.velocity * 14)) }
        return 0
    }
}

/// The motifs. Each one is drawn in the dot's own square, so they scale with it.
enum DotFacePainter {

    static func draw(
        face: DotFace,
        style: WorldStyle,
        phase: Double,
        speed: Double,
        context: inout GraphicsContext,
        size: CGSize
    ) {
        let side = min(size.width, size.height)
        let centre = CGPoint(x: size.width / 2, y: size.height / 2)
        let accent = style.accent
        let faint = accent.opacity(0.35)

        switch face {
        case .rose:
            ring(&context, centre, side * 0.38, faint, 1)
            for index in 0..<4 {
                let angle = Double(index) * .pi / 2
                let reach = side * (index == 0 ? 0.44 : 0.4)
                let tip = CGPoint(
                    x: centre.x + cos(angle - .pi / 2) * reach,
                    y: centre.y + sin(angle - .pi / 2) * reach
                )
                let left = CGPoint(
                    x: centre.x + cos(angle - .pi / 2 - 0.35) * side * 0.1,
                    y: centre.y + sin(angle - .pi / 2 - 0.35) * side * 0.1
                )
                let right = CGPoint(
                    x: centre.x + cos(angle - .pi / 2 + 0.35) * side * 0.1,
                    y: centre.y + sin(angle - .pi / 2 + 0.35) * side * 0.1
                )
                let kite = Path { path in
                    path.move(to: tip)
                    path.addLine(to: left)
                    path.addLine(to: right)
                    path.closeSubpath()
                }
                context.fill(kite, with: .color(accent.opacity(index == 0 ? 0.95 : 0.45)))
            }

        case .horizon:
            // An attitude indicator: sky above, ground below, a fixed index line.
            let clipRect = CGRect(
                x: centre.x - side * 0.4, y: centre.y - side * 0.4,
                width: side * 0.8, height: side * 0.8
            )
            context.clip(to: Path(ellipseIn: clipRect))
            context.fill(
                Path(CGRect(x: 0, y: 0, width: size.width, height: centre.y)),
                with: .color(Color(hex: 0x4A7FB5).opacity(0.75))
            )
            context.fill(
                Path(CGRect(x: 0, y: centre.y, width: size.width, height: centre.y)),
                with: .color(Color(hex: 0x7A4A20).opacity(0.8))
            )
            context.stroke(
                Path { path in
                    path.move(to: CGPoint(x: centre.x - side * 0.4, y: centre.y))
                    path.addLine(to: CGPoint(x: centre.x + side * 0.4, y: centre.y))
                },
                with: .color(.white.opacity(0.9)), lineWidth: 1.2
            )

        case .orbit:
            ring(&context, centre, side * 0.4, faint, 1)
            var ellipse = Path(ellipseIn: CGRect(
                x: centre.x - side * 0.44, y: centre.y - side * 0.13,
                width: side * 0.88, height: side * 0.26
            ))
            ellipse = ellipse.applying(
                CGAffineTransform(translationX: -centre.x, y: -centre.y)
                    .concatenating(CGAffineTransform(rotationAngle: -0.4))
                    .concatenating(CGAffineTransform(translationX: centre.x, y: centre.y))
            )
            context.stroke(ellipse, with: .color(accent.opacity(0.8)), lineWidth: 1.4)
            let planet = side * 0.12
            context.fill(
                Path(ellipseIn: CGRect(
                    x: centre.x - planet, y: centre.y - planet,
                    width: planet * 2, height: planet * 2
                )),
                with: .color(accent.opacity(0.3))
            )

        case .spoon:
            let bowl = side * 0.2
            context.stroke(
                Path(ellipseIn: CGRect(
                    x: centre.x - bowl, y: centre.y - side * 0.34,
                    width: bowl * 2, height: bowl * 1.5
                )),
                with: .color(accent.opacity(0.75)), lineWidth: 1.6
            )
            context.stroke(
                Path { path in
                    path.move(to: CGPoint(x: centre.x, y: centre.y + side * 0.34))
                    path.addLine(to: CGPoint(x: centre.x, y: centre.y - side * 0.2))
                },
                with: .color(accent.opacity(0.5)), lineWidth: 2.4
            )

        case .grain:
            for index in -1...1 {
                let x = centre.x + Double(index) * side * 0.18
                context.stroke(
                    Path { path in
                        path.move(to: CGPoint(x: x, y: centre.y + side * 0.36))
                        path.addQuadCurve(
                            to: CGPoint(x: x + Double(index) * side * 0.06, y: centre.y - side * 0.34),
                            control: CGPoint(x: x + Double(index) * side * 0.16, y: centre.y)
                        )
                    },
                    with: .color(accent.opacity(0.55)), lineWidth: 1.6
                )
                for ear in 0..<4 {
                    let y = centre.y - side * 0.3 + Double(ear) * side * 0.12
                    context.fill(
                        Path(ellipseIn: CGRect(
                            x: x + Double(index) * side * 0.05 - side * 0.035,
                            y: y - side * 0.025,
                            width: side * 0.07, height: side * 0.05
                        )),
                        with: .color(accent.opacity(0.5))
                    )
                }
            }

        case .blade:
            let teeth = 16
            let outer = side * 0.44
            let inner = side * 0.37
            var saw = Path()
            for index in 0...(teeth * 2) {
                let angle = Double(index) / Double(teeth * 2) * 2 * .pi
                let radius = index % 2 == 0 ? outer : inner
                let point = CGPoint(
                    x: centre.x + cos(angle) * radius,
                    y: centre.y + sin(angle) * radius
                )
                if index == 0 { saw.move(to: point) } else { saw.addLine(to: point) }
            }
            saw.closeSubpath()
            context.stroke(saw, with: .color(accent.opacity(0.7)), lineWidth: 1.2)

        case .bubble:
            for index in 0..<4 {
                let drift = WorldScene.wrap(phase * 0.5 + Double(index) * 22, 88) / 88
                let radius = side * (0.04 + Double(index % 2) * 0.025)
                let x = centre.x + sin(drift * 6 + Double(index)) * side * 0.22
                let y = centre.y + side * 0.36 - drift * side * 0.72
                context.stroke(
                    Path(ellipseIn: CGRect(
                        x: x - radius, y: y - radius, width: radius * 2, height: radius * 2
                    )),
                    with: .color(accent.opacity(0.65 * (1 - drift))), lineWidth: 1.2
                )
            }

        case .vane:
            let arrow = Path { path in
                path.move(to: CGPoint(x: centre.x, y: centre.y - side * 0.4))
                path.addLine(to: CGPoint(x: centre.x + side * 0.13, y: centre.y - side * 0.18))
                path.addLine(to: CGPoint(x: centre.x - side * 0.13, y: centre.y - side * 0.18))
                path.closeSubpath()
            }
            context.fill(arrow, with: .color(accent.opacity(0.85)))
            context.stroke(
                Path { path in
                    path.move(to: CGPoint(x: centre.x, y: centre.y - side * 0.18))
                    path.addLine(to: CGPoint(x: centre.x, y: centre.y + side * 0.38))
                },
                with: .color(accent.opacity(0.45)), lineWidth: 2
            )

        case .foam:
            let glass = Path { path in
                path.move(to: CGPoint(x: centre.x - side * 0.2, y: centre.y - side * 0.3))
                path.addLine(to: CGPoint(x: centre.x - side * 0.15, y: centre.y + side * 0.34))
                path.addLine(to: CGPoint(x: centre.x + side * 0.15, y: centre.y + side * 0.34))
                path.addLine(to: CGPoint(x: centre.x + side * 0.2, y: centre.y - side * 0.3))
            }
            context.stroke(glass, with: .color(accent.opacity(0.6)), lineWidth: 1.6)
            for index in 0..<3 {
                let radius = side * 0.045
                let x = centre.x - side * 0.12 + Double(index) * side * 0.12
                let y = centre.y - side * 0.3 + sin(phase / 90 + Double(index)) * side * 0.03
                context.fill(
                    Path(ellipseIn: CGRect(
                        x: x - radius, y: y - radius, width: radius * 2, height: radius * 2
                    )),
                    with: .color(accent.opacity(0.55))
                )
            }

        case .stopwatch:
            ring(&context, centre, side * 0.42, faint, 1)
            for index in 0..<12 {
                let angle = Double(index) / 12 * 2 * .pi
                let outer = side * 0.42
                let inner = outer - side * (index % 3 == 0 ? 0.09 : 0.05)
                context.stroke(
                    Path { path in
                        path.move(to: CGPoint(
                            x: centre.x + cos(angle) * inner, y: centre.y + sin(angle) * inner
                        ))
                        path.addLine(to: CGPoint(
                            x: centre.x + cos(angle) * outer, y: centre.y + sin(angle) * outer
                        ))
                    },
                    with: .color(accent.opacity(index % 3 == 0 ? 0.8 : 0.4)),
                    lineWidth: index % 3 == 0 ? 2 : 1
                )
            }

        case .plain:
            ring(&context, centre, side * 0.42, faint, 1)
            ring(&context, centre, side * 0.34, accent.opacity(0.18), 0.8)
        }

        _ = speed
    }

    private static func ring(
        _ context: inout GraphicsContext, _ centre: CGPoint,
        _ radius: Double, _ color: Color, _ width: Double
    ) {
        context.stroke(
            Path(ellipseIn: CGRect(
                x: centre.x - radius, y: centre.y - radius,
                width: radius * 2, height: radius * 2
            )),
            with: .color(color), lineWidth: width
        )
    }
}
