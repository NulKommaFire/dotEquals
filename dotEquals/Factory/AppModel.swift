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
    enum DragAxis { case undecided, fine, coarse }
    @ObservationIgnored private var dragAxis: DragAxis = .undecided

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

    /// Travel per notch before the gesture starts to accelerate.
    private let pointsPerNotch: Double = 8
    /// How far the thumb moves before the gesture picks an axis.
    private let axisLockDistance: Double = 10
    /// Travel that stays strictly linear, so small corrections are predictable.
    private let linearRange: Double = 56

    /// Called on every frame of a drag, with the translation since the finger
    /// went down — not a delta. Three rules make this feel like an object:
    ///
    /// 1. The gesture commits to one axis. Sideways is fine, up and down is
    ///    ten times coarser. Running both at once meant a 10pt wobble during a
    ///    fine drag silently added a whole unit.
    /// 2. The notch is sized from the value you started on, so the dot is as
    ///    useful at 35,000 feet as it is at 1.2.
    /// 3. Past the linear range the gesture accelerates with distance rather
    ///    than speed, which keeps it exactly reversible: the value is a pure
    ///    function of where your finger is, so dragging back to the start
    ///    always lands on the number you left.
    func drag(from start: Double, translation: CGSize, velocity: CGSize) {
        clock.isDragging = true

        if dragAxis == .undecided {
            let sideways = abs(translation.width)
            let upDown = abs(translation.height)
            guard max(sideways, upDown) >= axisLockDistance else {
                clock.velocity = velocity.width / 1000
                return
            }
            dragAxis = sideways >= upDown ? .fine : .coarse
        }

        let coarse = dragAxis == .coarse
        // The scene follows the axis being dragged, so a vertical drag moves
        // the world too.
        clock.velocity = (coarse ? -velocity.height : velocity.width) / 1000

        let distance = coarse ? -translation.height : translation.width
        let notches = self.notches(for: distance)
        let increment = notch(from: start, coarse: coarse)

        // Add whole notches to the starting value rather than snapping it, so
        // a typed 42.37 steps to 43.37 instead of jerking to 43.
        let raw = start + notches * increment
        value = max(cleaned(raw, increment: increment), inputUnit.inputMinimum)
        detent = Int(notches)
    }

    func endDrag() {
        clock.isDragging = false
        dragAxis = .undecided
        persist()
    }

    /// Distance to whole notches: linear at first, then accelerating. An odd
    /// function of distance, so the gesture undoes itself exactly.
    private func notches(for distance: Double) -> Double {
        let magnitude = abs(distance)
        let direction: Double = distance < 0 ? -1 : 1
        let straight = min(magnitude, linearRange) / pointsPerNotch
        let beyond = max(0, magnitude - linearRange) / pointsPerNotch
        return direction * (straight + beyond + beyond * beyond / 40).rounded()
    }

    /// One notch, sized to the number being changed: two orders of magnitude
    /// below it, and never finer than a unit that insists on its own step.
    private func notch(from start: Double, coarse: Bool) -> Double {
        let step = inputUnit.inputStep > 0 ? inputUnit.inputStep : 0.1
        // Floored at the unit's own scale so the notch does not collapse to
        // nothing when the value is at or near zero.
        let magnitude = max(abs(start), step * 10)
        let decade = pow(10, (log10(magnitude)).rounded(.down) - 2)
        // Kitchen measures stay in quarters, and units counted in whole
        // numbers stay whole.
        let fractions = inputUnit.prefersFractions
        let quantum = (fractions || step >= 1) ? step : 0.001
        let fine = max(decade, quantum)
        // A coarse notch is ten fine ones, except in the kitchen, where four
        // quarter-cups make the useful jump.
        return coarse ? fine * (fractions ? 4 : 10) : fine
    }

    /// Clears binary float dust without throwing away the user's precision.
    private func cleaned(_ raw: Double, increment: Double) -> Double {
        let places = min(8, max(0, Int(-(log10(increment)).rounded(.down)) + 2))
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
