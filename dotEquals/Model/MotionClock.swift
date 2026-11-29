//
//  MotionClock.swift
//  dotEquals
//
//  One velocity drives the number, the background and the haptics. It lives in
//  a plain class rather than an observable one: the backdrop integrates it
//  sixty times a second, and nothing should re-render the screen for that.
//

import Foundation

final class MotionClock {

    /// Signed drag speed, in points per millisecond.
    var velocity: Double = 0
    var isDragging: Bool = false

    /// Accumulated travel for scrolling scenes, in points.
    private(set) var phase: Double = 0
    /// Accumulated travel for zoom-through scenes, in cycles.
    private(set) var depth: Double = 0
    /// Drag speed normalised to 0…1, which scenes use for intensity.
    private(set) var speed: Double = 0

    private var lastTick: TimeInterval = 0

    /// How fast a drag has to be before the scene is at full intensity.
    private let fullSpeed: Double = 1.5
    /// How hard a flick is allowed to drive the scene, so it never strobes.
    private let maxFlow: Double = 2.6

    func advance(to time: TimeInterval, gain: Double, idle: Double, reduceMotion: Bool) {
        defer { lastTick = time }
        guard lastTick > 0 else { return }
        let delta = min(50, max(0, (time - lastTick) * 1000))
        guard delta > 0 else { return }

        if !isDragging {
            velocity *= pow(0.935, delta / 16.7)
            if abs(velocity) < 0.004 { velocity = 0 }
        }

        speed = min(1, abs(velocity) / fullSpeed)

        guard !reduceMotion else { return }

        // Signed, so dragging back runs the world backwards with the number.
        let driven = max(-maxFlow, min(maxFlow, velocity * gain))
        phase += (idle + driven) * delta
        depth += (idle * 0.25 + driven * 0.55) * delta / 900
    }

    /// Called when a world changes, so the new scene does not inherit a flick.
    func reset() {
        velocity = 0
        speed = 0
    }
}
