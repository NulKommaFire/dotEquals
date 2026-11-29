//
//  AppModel.swift
//  dotEquals
//
//  Replaces IOSViewController. The old one kept nine @Published properties
//  whose didSet handlers called each other, which is where the index crashes
//  came from. Here the lists are computed from the selection, so they cannot
//  fall out of step with it.
//

import SwiftUI

@Observable
final class AppModel {

    enum Mode: String {
        /// Dimension by dimension, in the instrument.
        case convert
        /// Activity by activity, each one its own world.
        case worlds
    }

    @ObservationIgnored let catalog = UnitCatalog.shared
    /// Deliberately not observed: the backdrop integrates it every frame.
    @ObservationIgnored let clock = MotionClock()

    var mode: Mode
    var activity: String
    var dimension: String
    var inputUnit: Unit
    var outputUnit: Unit
    var value: Double

    var isTypingValue = false
    /// Typing updates the conversion live; waiting for Done would leave the
    /// two halves of the screen disagreeing while you type.
    var typedValue = "" {
        didSet {
            guard isTypingValue, typedValue != oldValue else { return }
            let cleaned = typedValue.replacingOccurrences(of: ",", with: ".")
            // An empty field leaves the last value standing: clearing the
            // text to type a new number should not blank the conversion.
            if let typed = Double(cleaned) {
                value = max(typed, inputUnit.inputMinimum)
            }
        }
    }
    var showSearch = false

    /// Counts the detents the dot has crossed, so haptics can fire on change.
    var detent: Int = 0

    /// A drag commits to one axis and stays there for the rest of the gesture.
    enum DragAxis { case undecided, horizontal, vertical }
    @ObservationIgnored private var dragAxis: DragAxis = .undecided
    @ObservationIgnored private var gear: Gear = .careful
    @ObservationIgnored private var smoothedSpeed: Double = 0
    @ObservationIgnored private var increments = Increments()
    @ObservationIgnored private var lastDistance: Double = 0
    /// Sub-notch travel carried to the next frame.
    @ObservationIgnored private var carry: Double = 0

    private let defaults = UserDefaults.standard
    private enum Key {
        static let mode = "selectedMode"
        static let activity = "selectedActivityName"
        static let dimension = "selectedDimensionName"
        static let inputUnit = "savedInputUnitID"
        static let outputUnit = "savedOutputUnitID"
        static let value = "savedInputValue"
    }

    // MARK: - Setting up

    init() {
        let catalog = UnitCatalog.shared
        let savedMode = Mode(rawValue: defaults.string(forKey: Key.mode) ?? "") ?? .worlds
        let savedActivity = defaults.string(forKey: Key.activity)
        let savedDimension = defaults.string(forKey: Key.dimension)

        mode = savedMode
        activity = catalog.activities.map(\.name).contains(savedActivity ?? "")
            ? savedActivity! : (catalog.activities.first?.name ?? "Sailing")
        dimension = catalog.dimensions.map(\.name).contains(savedDimension ?? "")
            ? savedDimension! : "Length"

        // The saved pair is only used if it still makes sense together.
        let saved = catalog.unit(id: defaults.integer(forKey: Key.inputUnit))
        let savedOut = catalog.unit(id: defaults.integer(forKey: Key.outputUnit))
        let fallback = catalog.unit(id: 120) ?? catalog.units[0]
        let input = saved ?? fallback
        inputUnit = input
        // A saved pair is kept only if it is still a sensible one. Reopening on
        // "12 nautical miles = 22,224,000 millimetres" helps nobody.
        let sane: Bool = {
            guard let savedOut, savedOut.factor > 0, input.factor > 0 else { return false }
            return abs(log10(savedOut.factor / input.factor)) <= 4
        }()
        if let savedOut, sane, savedOut.dimension == input.dimension, savedOut.id != input.id {
            outputUnit = savedOut
        } else {
            outputUnit = catalog.counterpart(for: input, among: catalog.units(inDimension: input.dimension))
                ?? input
        }

        let savedValue = defaults.double(forKey: Key.value)
        value = savedValue > input.inputMinimum ? savedValue : max(1, input.inputMinimum)

        // Keep the world and the unit consistent with each other on launch.
        if mode == .worlds, !input.activities.contains(activity) {
            if let home = input.activities.first { activity = home } else { mode = .convert }
        }
        if mode == .convert { dimension = input.dimension }
    }

    // MARK: - What the screen shows

    var world: WorldStyle {
        mode == .worlds ? (WorldStyle.world(named: activity) ?? WorldStyle.all[0]) : WorldStyle.instrumentLight
    }

    func world(for scheme: ColorScheme) -> WorldStyle {
        mode == .worlds
            ? (WorldStyle.world(named: activity) ?? WorldStyle.all[0])
            : WorldStyle.instrument(for: scheme)
    }

    /// Every unit the current world or dimension offers.
    var candidates: [Unit] {
        mode == .worlds ? catalog.units(inActivity: activity) : catalog.units(inDimension: dimension)
    }

    /// Input units, grouped by dimension — a world spans several of them.
    var inputGroups: [(dimension: String, units: [Unit])] {
        let grouped = Dictionary(grouping: candidates, by: \.dimension)
        return grouped.keys.sorted().map { ($0, grouped[$0] ?? []) }
    }

    var outputChoices: [Unit] {
        candidates.filter { $0.dimension == inputUnit.dimension && $0.id != inputUnit.id }
    }

    var outputValue: Double { convert(value, from: inputUnit, to: outputUnit) }

    var inputText: String {
        inputUnit.prefersFractions ? FractionFormat.display(value) : NumberFormat.display(value)
    }

    var outputText: String {
        outputUnit.prefersFractions
            ? FractionFormat.display(outputValue)
            : NumberFormat.display(outputValue, compact: true)
    }

    /// The fact the panel shows, with the unit it belongs to.
    var fact: String { catalog.factLine(for: inputUnit) }

    // MARK: - Choosing

    func select(activity name: String) {
        guard name != activity else { return }
        activity = name
        clock.reset()
        // A world opens on its own signature measurement, which is a better
        // introduction than whatever unit the last world happened to leave.
        if let unit = headlineUnit(of: name) {
            select(input: unit, resetOutput: true)
            let opening = WorldStyle.world(named: name)?.headlineValue ?? 1
            value = max(opening, unit.inputMinimum)
        }
        persist()
    }

    /// The unit a world leads with, falling back to anything it does have.
    private func headlineUnit(of name: String) -> Unit? {
        let units = catalog.units(inActivity: name)
        if let style = WorldStyle.world(named: name),
           let headline = units.first(where: { $0.id == style.headline }) {
            return headline
        }
        return catalog.defaultUnit(in: units)
    }

    func select(dimension name: String) {
        guard name != dimension else { return }
        dimension = name
        clock.reset()
        let units = catalog.units(inDimension: name)
        if let unit = catalog.defaultUnit(in: units) { select(input: unit, resetOutput: true) }
        persist()
    }

    /// `resetOutput` is for a change of world: the unit opposite should be the
    /// one this world would choose, not whatever the last world left behind.
    func select(input unit: Unit, resetOutput: Bool = false) {
        inputUnit = unit
        if mode == .convert { dimension = unit.dimension }
        if value < unit.inputMinimum { value = unit.inputMinimum }
        if resetOutput || outputUnit.dimension != unit.dimension || outputUnit.id == unit.id {
            outputUnit = catalog.counterpart(for: unit, among: candidates)
                ?? catalog.counterpart(for: unit, among: catalog.units(inDimension: unit.dimension))
                ?? unit
        }
        persist()
    }

    func select(output unit: Unit) {
        guard unit.dimension == inputUnit.dimension else { return }
        outputUnit = unit
        persist()
    }

    /// Double-tap the dot: the conversion turns round and keeps its reading.
    func swapUnits() {
        guard outputUnit.id != inputUnit.id else { return }
        let converted = outputValue
        let oldInput = inputUnit
        inputUnit = outputUnit
        outputUnit = oldInput
        value = max(converted, inputUnit.inputMinimum)
        persist()
    }

    func apply(searchResult unit: Unit) {
        // A search result is a fresh start, so the unit opposite is chosen for
        // it rather than inherited from whatever was on screen before.
        if mode == .worlds, unit.activities.contains(activity) {
            select(input: unit, resetOutput: true)
        } else if mode == .worlds, let home = unit.activities.first {
            activity = home
            select(input: unit, resetOutput: true)
        } else {
            mode = .convert
            dimension = unit.dimension
            select(input: unit, resetOutput: true)
        }
        showSearch = false
    }

    func set(mode newMode: Mode) {
        guard newMode != mode else { return }
        mode = newMode
        clock.reset()
        if newMode == .convert {
            dimension = inputUnit.dimension
        } else if !inputUnit.activities.contains(activity) {
            if let unit = headlineUnit(of: activity) { select(input: unit, resetOutput: true) }
        }
        persist()
    }

    // MARK: - The dot

    /// How far the thumb moves before the gesture picks an axis.
    private let axisLockDistance: Double = 10

    /// The three gears. A notch is the base increment multiplied by the gear,
    /// and the faster you drag the further you travel for each one — so a
    /// flick is not just a fast version of a careful nudge, it is a coarser
    /// one that lands on rounder numbers.
    private enum Gear: Equatable {
        case careful, brisk, fast

        /// How far the thumb travels for one notch in this gear.
        var travel: Double {
            switch self {
            case .careful: return 8
            case .brisk: return 22
            case .fast: return 44
            }
        }

        /// Points per millisecond, smoothed, with a little hysteresis so the
        /// gear does not chatter at a threshold.
        static func engaged(at speed: Double, from current: Gear) -> Gear {
            switch current {
            case .careful:
                if speed > 2.0 { return .fast }
                if speed > 0.6 { return .brisk }
                return .careful
            case .brisk:
                if speed > 2.0 { return .fast }
                if speed < 0.45 { return .careful }
                return .brisk
            case .fast:
                if speed < 0.45 { return .careful }
                if speed < 1.5 { return .brisk }
                return .fast
            }
        }
    }

    /// Called on every frame of a drag, with the translation since the finger
    /// went down. The model it implements:
    ///
    /// - Right or up increases, left or down decreases. The gesture commits to
    ///   whichever axis it started on, so a wobble cannot add anything.
    /// - **Speed picks the gear, not the axis.** Careful moves one base
    ///   increment at a time, brisk moves ten, a flick moves a hundred.
    /// - Every step lands on a multiple of the gear's own increment, so a
    ///   brisk drag from 63.1 goes to 64, not 64.1. Rounding happens in the
    ///   direction you are dragging.
    /// - The base increment is sized to the number, so 0.1 near 63 and 100
    ///   near 35,000.
    ///
    /// This is deliberately path-dependent: dragging out and back no longer
    /// returns the exact starting value, because landing on round numbers
    /// matters more than being able to undo by feel.
    func drag(translation: CGSize, velocity: CGSize) {
        clock.isDragging = true

        if dragAxis == .undecided {
            let sideways = abs(translation.width)
            let upDown = abs(translation.height)
            guard max(sideways, upDown) >= axisLockDistance else {
                clock.velocity = velocity.width / 1000
                return
            }
            dragAxis = sideways >= upDown ? .horizontal : .vertical
            increments = self.increments(around: value)
            gear = .careful
            carry = 0
            // Only the distance it took to decide is discarded, not everything
            // travelled so far: a flick can arrive as a single coalesced event,
            // and setting this to the current distance threw the whole gesture
            // away.
            lastDistance = along(translation) > 0 ? axisLockDistance : -axisLockDistance
            // Seed the smoothing with the speed we already have, so a flick
            // does not have to spend three frames climbing out of zero.
            smoothedSpeed = abs(along(velocity)) / 1000
        }

        let distance = along(translation)
        let speed = abs(along(velocity)) / 1000
        clock.velocity = along(velocity) / 1000

        // Smoothed, because a raw velocity sample jumps around enough to flip
        // gears several times a second.
        smoothedSpeed = smoothedSpeed * 0.7 + speed * 0.3
        gear = Gear.engaged(at: smoothedSpeed, from: gear)

        let delta = distance - lastDistance
        lastDistance = distance
        guard delta != 0 else { return }

        // Rounded, not truncated: the first step lands halfway into a notch,
        // so a short flick in a high gear still does something. The remainder
        // carries, so the error never accumulates.
        carry += delta / gear.travel
        let steps = carry.rounded()
        guard steps != 0 else { return }
        carry -= steps

        let notch = self.notch(for: gear)
        // Round towards travel first, so a step out of 63.1 lands on 64 going
        // up and 63 going down, and every step after that is a whole notch.
        let position = value / notch
        let rounded = steps > 0
            ? (position + 1e-6).rounded(.down)
            : (position - 1e-6).rounded(.up)
        let next = (rounded + steps) * notch

        value = max(cleaned(next, increment: notch), inputUnit.inputMinimum)
        detent &+= Int(steps)
    }

    func endDrag() {
        clock.isDragging = false
        dragAxis = .undecided
        persist()
    }

    private func along(_ vector: CGSize) -> Double {
        dragAxis == .vertical ? -vector.height : vector.width
    }

    /// What each gear is worth for the number being changed.
    ///
    /// Careful is always the unit's own step — 0.1 of a litre, a quarter cup,
    /// a whole foot of sea water — whatever the size of the number. Sizing
    /// the careful step by magnitude was the mistake: at 143 litres the
    /// finest move became a whole litre, so there was no way to nudge.
    ///
    /// The upper gears exist to cover ground, so those do scale: brisk is ten
    /// careful steps, or one hundredth of the number, whichever is larger.
    private func increments(around value: Double) -> Increments {
        let careful = inputUnit.inputStep > 0 ? inputUnit.inputStep : 0.1
        let magnitude = max(abs(value), careful * 10)
        let hundredth = pow(10, (log10(magnitude)).rounded(.down) - 2)
        let brisk = max(careful * 10, hundredth)
        return Increments(careful: careful, brisk: brisk, fast: brisk * 10)
    }

    struct Increments {
        var careful: Double = 0.1
        var brisk: Double = 1
        var fast: Double = 10
    }

    private func notch(for gear: Gear) -> Double {
        switch gear {
        case .careful: return increments.careful
        case .brisk: return increments.brisk
        case .fast: return increments.fast
        }
    }

    /// Clears binary float dust from the snapped value.
    private func cleaned(_ raw: Double, increment: Double) -> Double {
        let places = min(8, max(0, Int(-(log10(increment)).rounded(.down)) + 1))
        let factor = pow(10, Double(places))
        return (raw * factor).rounded() / factor
    }

    // MARK: - Typing

    func beginTyping() {
        typedValue = ""
        isTypingValue = true
    }

    func commitTyping() {
        let cleaned = typedValue.replacingOccurrences(of: ",", with: ".")
        if let typed = Double(cleaned) {
            value = max(typed, inputUnit.inputMinimum)
        }
        isTypingValue = false
        persist()
    }

    // MARK: - Remembering

    private func persist() {
        defaults.set(mode.rawValue, forKey: Key.mode)
        defaults.set(activity, forKey: Key.activity)
        defaults.set(dimension, forKey: Key.dimension)
        defaults.set(inputUnit.id, forKey: Key.inputUnit)
        defaults.set(outputUnit.id, forKey: Key.outputUnit)
        defaults.set(value, forKey: Key.value)
    }
}
