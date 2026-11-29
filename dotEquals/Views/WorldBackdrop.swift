//
//  WorldBackdrop.swift
//  dotEquals
//
//  The ground, the scene and a scrim that keeps the numbers legible however
//  busy the scene gets. This is the only view that advances the clock.
//

import SwiftUI

struct WorldBackdrop: View {

    let style: WorldStyle
    let clock: MotionClock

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
