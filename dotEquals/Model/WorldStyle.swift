//
//  WorldStyle.swift
//  dotEquals
//
//  Each activity is a place, not a filter. A world owns its ground, its light,
//  the face on the dot, what moves behind the numbers and the voice its facts
//  are written in. Adding a world is adding a row to this registry.
//

import SwiftUI

/// What moves in the background, and along which axis.
enum SceneKind {
    /// Bands of swell rolling across the screen.
    case swell
    /// Cloud decks swelling past the camera.
    case clouds
    /// A starfield streaming outward.
    case stars
    /// Bubbles rising in a pan.
    case simmer
    /// Ploughed furrows passing underneath.
    case furrows
    /// Wood grain and a rule sliding sideways.
    case grain
    /// Rain driven across the screen by the wind.
    case rain
    /// Track lanes sweeping past.
    case lanes
    /// Water going up as you go down.
    case descent
    /// Foam and fine bubbles in a glass.
    case foam
    /// A vernier scale sliding under a hairline.
    case vernier

    /// Zoom-through scenes read depth; the rest scroll along an axis.
    var isZoom: Bool { self == .clouds || self == .stars }
}

/// The motif drawn on the dot.
enum DotFace {
    case rose, horizon, orbit, spoon, grain, blade, bubble, vane, foam, stopwatch, plain

    /// Faces that turn with the phase, so the dot keeps the world's rhythm.
    var spins: Bool {
        switch self {
        case .rose, .orbit, .blade, .stopwatch: return true
        default: return false
        }
    }

    /// Faces that lean into the drag, like an instrument under acceleration.
    var banks: Bool {
        switch self {
        case .horizon, .vane: return true
        default: return false
        }
    }
}

struct WorldStyle: Identifiable, Equatable {

    var id: String { name }

    /// The activity name in the data, or `instrumentName` for the Convert tab.
    let name: String
    let symbol: String
    let scene: SceneKind
    let face: DotFace
    /// What the fact panel calls itself here.
    let factLabel: String

    let ground: [Color]
    let ink: Color
    let accent: Color
    let dotFill: Color
    /// The colour of the equals bars, which must contrast with `dotFill`
    /// rather than with the world: the instrument has a dark dot on a pale
    /// ground, and reading `lightInk` there drew black bars on black.
    let dotInk: Color
    /// Light ink over a dark world, or the other way round.
    let lightInk: Bool

    /// How strongly a drag drives the scene, and how much it drifts at rest.
    let gain: Double
    let idle: Double
    /// The unit this world opens on: its signature measurement.
    let headline: Int
    /// And the value it opens with, so the first screen says something.
    let headlineValue: Double

    var inkSoft: Color { ink.opacity(0.62) }
    var inkFaint: Color { ink.opacity(0.34) }

    static let instrumentName = "Instrument"

    // MARK: - The registry

    /// The order worlds appear in: the journey, not the alphabet.
    static let activityOrder = [
        "Sailing", "Diving", "Flying", "Space Travel",
        "Weather", "Running", "Cooking", "Brewing",
        "Farming", "Carpentry",
    ]

    static func order(of activity: String) -> Int {
        activityOrder.firstIndex(of: activity) ?? activityOrder.count
    }

    static let all: [WorldStyle] = [
        WorldStyle(
            name: "Sailing", symbol: "sailboat.fill", scene: .swell, face: .rose,
            factLabel: "From the log",
            ground: [Color(hex: 0x1D5E72), Color(hex: 0x0A2234), Color(hex: 0x05151F)],
            ink: Color(hex: 0xEAF2F6), accent: Color(hex: 0xE8B870),
            dotFill: Color(hex: 0x0E3448), dotInk: Color(hex: 0xFFFFFF), lightInk: true, gain: 1.0, idle: 0.10, headline: 127, headlineValue: 12
        ),
        WorldStyle(
            name: "Diving", symbol: "water.waves", scene: .descent, face: .bubble,
            factLabel: "From the dive table",
            ground: [Color(hex: 0x12688C), Color(hex: 0x073A55), Color(hex: 0x01121D)],
            ink: Color(hex: 0xE6F4FA), accent: Color(hex: 0x7FE3D0),
            dotFill: Color(hex: 0x05293C), dotInk: Color(hex: 0xFFFFFF), lightInk: true, gain: 0.9, idle: 0.14, headline: 301, headlineValue: 30
        ),
        WorldStyle(
            name: "Flying", symbol: "airplane", scene: .clouds, face: .horizon,
            factLabel: "From the flight manual",
            ground: [Color(hex: 0x1B2450), Color(hex: 0x6B4A7D), Color(hex: 0xBF6A46)],
            ink: Color(hex: 0xFFF3E4), accent: Color(hex: 0xFFC27A),
            dotFill: Color(hex: 0x24183A), dotInk: Color(hex: 0xFFFFFF), lightInk: true, gain: 1.1, idle: 0.12, headline: 118, headlineValue: 35000
        ),
        WorldStyle(
            name: "Space Travel", symbol: "moon.stars.fill", scene: .stars, face: .orbit,
            factLabel: "From the almanac",
            ground: [Color(hex: 0x1A1340), Color(hex: 0x0B0C18), Color(hex: 0x05050C)],
            ink: Color(hex: 0xE8EAF6), accent: Color(hex: 0x9BA8FF),
            dotFill: Color(hex: 0x171A36), dotInk: Color(hex: 0xFFFFFF), lightInk: true, gain: 1.3, idle: 0.08, headline: 130, headlineValue: 1
        ),
        WorldStyle(
            name: "Weather", symbol: "cloud.rain.fill", scene: .rain, face: .vane,
            factLabel: "From the station",
            ground: [Color(hex: 0x4A5664), Color(hex: 0x2A323C), Color(hex: 0x171C22)],
            ink: Color(hex: 0xEEF2F6), accent: Color(hex: 0xF2C14E),
            dotFill: Color(hex: 0x1E242B), dotInk: Color(hex: 0xFFFFFF), lightInk: true, gain: 1.4, idle: 0.18, headline: 303, headlineValue: 6
        ),
        WorldStyle(
            name: "Running", symbol: "figure.run", scene: .lanes, face: .stopwatch,
            factLabel: "From the track",
            ground: [Color(hex: 0x9E3A28), Color(hex: 0x6B2219), Color(hex: 0x3A120E)],
            ink: Color(hex: 0xFFEDE6), accent: Color(hex: 0xFFC14D),
            dotFill: Color(hex: 0x4A1710), dotInk: Color(hex: 0xFFFFFF), lightInk: true, gain: 1.2, idle: 0.16, headline: 311, headlineValue: 5
        ),
        WorldStyle(
            name: "Cooking", symbol: "fork.knife", scene: .simmer, face: .spoon,
            factLabel: "From the kitchen",
            ground: [Color(hex: 0xFDF6EA), Color(hex: 0xF6E3C8), Color(hex: 0xEFD2A8)],
            ink: Color(hex: 0x3A2616), accent: Color(hex: 0xB45A22),
            dotFill: Color(hex: 0xFFFFFF), dotInk: Color(hex: 0x1C1A15), lightInk: false, gain: 0.8, idle: 0.12, headline: 162, headlineValue: 0.75
        ),
        WorldStyle(
            name: "Brewing", symbol: "mug.fill", scene: .foam, face: .foam,
            factLabel: "From the brewhouse",
            ground: [Color(hex: 0xFBEAC4), Color(hex: 0xEDC878), Color(hex: 0xD9A64E)],
            ink: Color(hex: 0x3C2410), accent: Color(hex: 0x9C4A1E),
            dotFill: Color(hex: 0xFFF8EA), dotInk: Color(hex: 0x1C1A15), lightInk: false, gain: 0.9, idle: 0.16, headline: 305, headlineValue: 1
        ),
        WorldStyle(
            name: "Farming", symbol: "leaf.fill", scene: .furrows, face: .grain,
            factLabel: "From the field",
            ground: [Color(hex: 0x3C5A33), Color(hex: 0x21381F), Color(hex: 0x14230F)],
            ink: Color(hex: 0xEEF4E6), accent: Color(hex: 0xE0C166),
            dotFill: Color(hex: 0x1B2E18), dotInk: Color(hex: 0xFFFFFF), lightInk: true, gain: 0.85, idle: 0.10, headline: 103, headlineValue: 1
        ),
        WorldStyle(
            name: "Carpentry", symbol: "hammer.fill", scene: .grain, face: .blade,
            factLabel: "From the workshop",
            ground: [Color(hex: 0xB07A38), Color(hex: 0x8A5722), Color(hex: 0x5E3A15)],
            ink: Color(hex: 0xFFF6E8), accent: Color(hex: 0xFFD9A0),
            dotFill: Color(hex: 0x4A2D0F), dotInk: Color(hex: 0xFFFFFF), lightInk: true, gain: 1.0, idle: 0.06, headline: 116, headlineValue: 12
        ),
    ]

    static let instrumentLight = WorldStyle(
        name: instrumentName, symbol: "ruler.fill", scene: .vernier, face: .plain,
        factLabel: "Where it comes from",
        ground: [Color(hex: 0xF5F4F1), Color(hex: 0xE8E6E0), Color(hex: 0xDCD9D1)],
        ink: Color(hex: 0x16140F), accent: Color(hex: 0x8A5A22),
        dotFill: Color(hex: 0x1C1A15), dotInk: Color(hex: 0xFFFFFF), lightInk: false, gain: 1.0, idle: 0.07, headline: 120, headlineValue: 1
    )

    static let instrumentDark = WorldStyle(
        name: instrumentName, symbol: "ruler.fill", scene: .vernier, face: .plain,
        factLabel: "Where it comes from",
        ground: [Color(hex: 0x1D1F24), Color(hex: 0x12141A), Color(hex: 0x0A0B0E)],
        ink: Color(hex: 0xF1EFEA), accent: Color(hex: 0xDCA868),
        dotFill: Color(hex: 0x2A2D34), dotInk: Color(hex: 0xFFFFFF), lightInk: true, gain: 1.0, idle: 0.07, headline: 120, headlineValue: 1
    )

    static func world(named name: String) -> WorldStyle? {
        all.first { $0.name == name }
    }

    static func instrument(for scheme: ColorScheme) -> WorldStyle {
        scheme == .dark ? instrumentDark : instrumentLight
    }

    // MARK: - Drawing colours

    /// The ground, as a gradient from the top of the screen down.
    var groundGradient: LinearGradient {
        LinearGradient(colors: ground, startPoint: .top, endPoint: .bottom)
    }

    /// A wash that keeps text legible wherever the scene is busiest.
    var scrim: LinearGradient {
        let shade = lightInk ? Color.black : Color.white
        return LinearGradient(
            stops: [
                .init(color: shade.opacity(lightInk ? 0.28 : 0.42), location: 0),
                .init(color: shade.opacity(0), location: 0.3),
                .init(color: shade.opacity(0), location: 0.62),
                .init(color: shade.opacity(lightInk ? 0.4 : 0.5), location: 1),
            ],
            startPoint: .top, endPoint: .bottom
        )
    }

    /// Ink that sits on the accent colour.
    var onAccent: Color { lightInk ? Color(hex: 0x14110E) : Color(hex: 0xFFFFFF) }
}
