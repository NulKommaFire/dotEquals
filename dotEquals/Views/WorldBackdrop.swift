//
//  WorldBackdrop.swift
//  dotEquals
//
//  The ground, the scene and a scrim that keeps the numbers legible however
//  busy the scene gets. This is the only view that advances the clock.
//

import SwiftUI

/// The world rail publishes where it ends, so the scenes that draw a hard-edged
/// instrument — the carpenter's rule, the vernier — can sit below it instead of
/// guessing at a fraction of the screen, which came out differently on every
/// device and every Dynamic Type size.
struct WorldRailBottom: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

/// The readout publishes where it begins, which closes the other side of the
/// gap. At accessibility text sizes the numbers grow upward into that gap, so
/// an instrument anchored only to the rail would end up underneath them.
struct ReadoutTop: PreferenceKey {
    static let defaultValue: CGFloat = .greatestFiniteMagnitude
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = min(value, nextValue())
    }
}

extension View {
    /// Reports this view's bottom edge in global coordinates, which is the
    /// space the backdrop's canvas draws in, since it ignores the safe area.
    func reportsRailBottom() -> some View {
        background(
            GeometryReader { proxy in
                Color.clear.preference(
                    key: WorldRailBottom.self,
                    value: proxy.frame(in: .global).maxY
                )
            }
        )
    }

    /// Reports this view's top edge, in the same space.
    func reportsReadoutTop() -> some View {
        background(
            GeometryReader { proxy in
                Color.clear.preference(
                    key: ReadoutTop.self,
                    value: proxy.frame(in: .global).minY
                )
            }
        )
    }
}

struct WorldBackdrop: View {

    let style: WorldStyle
    let clock: MotionClock
    /// Zero until the rail has been measured; the scenes fall back to a
    /// fraction for that one frame.
    var railBottom: CGFloat = 0
    /// Infinite until the readout has been measured.
    var readoutTop: CGFloat = .greatestFiniteMagnitude

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            style.groundGradient

            TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: scenePhase != .active)) { timeline in
                Canvas { context, size in
                    clock.advance(
                        to: timeline.date.timeIntervalSinceReferenceDate,
                        gain: style.gain,
                        idle: style.idle,
                        reduceMotion: reduceMotion
                    )
                    WorldScene.draw(
                        style: style,
                        phase: clock.phase,
                        depth: clock.depth,
                        speed: clock.speed,
                        flow: clock.speed * (clock.velocity < 0 ? -1 : 1),
                        railBottom: railBottom,
                        readoutTop: readoutTop,
                        context: &context,
                        size: size
                    )
                }
            }

            style.scrim
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
