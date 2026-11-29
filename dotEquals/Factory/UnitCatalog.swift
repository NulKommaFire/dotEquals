//
//  UnitCatalog.swift
//  dotEquals
//
//  One place that knows what units and categories exist, so views and the
//  model never filter the raw arrays themselves.
//

import Foundation

struct UnitCatalog {

    static let shared = UnitCatalog()

    let units: [Unit]
    let categories: [Category]
    /// Dimensions (Length, Mass…) and activities (Sailing, Brewing…), by name.
    let dimensions: [Category]
    let activities: [Category]

    private let unitsByID: [Int: Unit]
    private let unitsByDimension: [String: [Unit]]
    private let unitsByActivity: [String: [Unit]]

    init(units: [Unit] = Units.units, categories: [Category] = Categories.categories) {
        self.units = units
        self.categories = categories
        self.dimensions = categories.filter { $0.type == "dimension" }
            .sorted { $0.name < $1.name }
        // Worlds are ordered by the registry so the rail reads as a journey
        // rather than an alphabet; anything unknown falls in at the end.
        self.activities = categories.filter { $0.type == "activity" }
            .sorted { WorldStyle.order(of: $0.name) < WorldStyle.order(of: $1.name) }
        self.unitsByID = Dictionary(units.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })

        var byDimension: [String: [Unit]] = [:]
        var byActivity: [String: [Unit]] = [:]
        for unit in units {
            byDimension[unit.dimension, default: []].append(unit)
            for activity in unit.activities {
                byActivity[activity, default: []].append(unit)
            }
        }
        // Largest unit first: the same order the old wheels used.
        self.unitsByDimension = byDimension.mapValues { $0.sorted { $0.factor > $1.factor } }
        self.unitsByActivity = byActivity.mapValues { $0.sorted { $0.factor > $1.factor } }
    }

    func unit(id: Int) -> Unit? { unitsByID[id] }

    func units(inDimension dimension: String) -> [Unit] {
        unitsByDimension[dimension] ?? []
    }

    func units(inActivity activity: String) -> [Unit] {
        unitsByActivity[activity] ?? []
    }

    /// The dimensions an activity touches, in the order its units suggest.
    func dimensions(inActivity activity: String) -> [String] {
        var seen: Set<String> = []
        return units(inActivity: activity).compactMap { unit in
            seen.insert(unit.dimension).inserted ? unit.dimension : nil
        }
        .sorted()
    }

    func baseUnit(ofDimension dimension: String) -> Unit? {
        let all = units(inDimension: dimension)
        return all.first(where: { $0.baseunit }) ?? all.first
    }

    /// The unit a dimension or activity should open on.
    func defaultUnit(in units: [Unit]) -> Unit? {
        units.first(where: { $0.baseunit }) ?? units.first
    }

    // MARK: - Search

    func search(_ query: String) -> [Unit] {
        let needle = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard !needle.isEmpty else { return [] }
        // Rank: name prefix, then name contains, then symbol, then dimension.
        func rank(_ unit: Unit) -> Int? {
            let name = unit.name.lowercased()
            if name.hasPrefix(needle) { return 0 }
            if name.contains(needle) { return 1 }
            if unit.symbol.lowercased() == needle { return 2 }
            if unit.symbol.lowercased().contains(needle) { return 3 }
            if unit.dimension.lowercased().contains(needle) { return 4 }
            if unit.activities.contains(where: { $0.lowercased().contains(needle) }) { return 5 }
            return nil
        }
        return units.compactMap { unit in rank(unit).map { (unit, $0) } }
            .sorted { ($0.1, $0.0.name) < ($1.1, $1.0.name) }
            .map(\.0)
    }

    // MARK: - Choosing the other side of a conversion

    /// Pairs whose obvious partner is cultural rather than arithmetic. Nobody
    /// asking for Celsius wants Kelvin, however close the two factors are.
    private static let obviousPartners: [Int: Int] = [
        53: 51,    // Celsius → Fahrenheit
        51: 53,    // Fahrenheit → Celsius
        52: 53,    // Kelvin → Celsius
        54: 51,    // Rankine → Fahrenheit
        334: 53,   // Réaumur → Celsius
        303: 80,   // Beaufort → knots
        301: 300,  // metres of sea water → atmospheres
        130: 131,  // astronomical units → light years
        127: 125,  // nautical miles → kilometres
        162: 161,  // cups → decilitres
        116: 114,  // inches → millimetres
    ]

    /// The unit to show opposite `input`: same dimension, the other side of
    /// the metric divide where there is one, and as close in size as the
    /// dimension allows. Metres to kilometres is right and useless.
    func counterpart(for input: Unit, among candidates: [Unit]) -> Unit? {
        let others = candidates.filter { $0.id != input.id && $0.dimension == input.dimension }
        guard !others.isEmpty else { return nil }

        if let partner = Self.obviousPartners[input.id],
           let match = others.first(where: { $0.id == partner }) {
            return match
        }

        let metric: Set<String> = ["SI", "Metric"]
        let customary: Set<String> = ["Imperial", "US"]
        let inputSystems = Set(input.systems)
        let wanted: Set<String>
        if !inputSystems.isDisjoint(with: customary) {
            wanted = metric
        } else if !inputSystems.isDisjoint(with: metric) {
            wanted = customary
        } else {
            wanted = []
        }

        let preferred = wanted.isEmpty
            ? []
            : others.filter { !Set($0.systems).isDisjoint(with: wanted) }
        let pool = preferred.isEmpty ? others : preferred

        return pool.min { distance($0, from: input) < distance($1, from: input) }
    }

    /// Orders of magnitude apart, with a nudge towards the unit people know.
    private func distance(_ candidate: Unit, from input: Unit) -> Double {
        guard candidate.factor > 0, input.factor > 0 else { return .greatestFiniteMagnitude }
        let gap = abs(log10(candidate.factor / input.factor))
        return candidate.baseunit ? gap * 0.8 : gap
    }

    // MARK: - Facts

    /// What the app has to say about a unit: the written fact if there is one,
    /// otherwise its plain definition. Never a fabricated story.
    func factLine(for unit: Unit) -> String {
        let written = unit.description.trimmingCharacters(in: .whitespacesAndNewlines)
        if !written.isEmpty { return written }

        guard let base = baseUnit(ofDimension: unit.dimension), base.id != unit.id else {
            return "Everything in \(unit.dimension.lowercased()) is measured against this one."
        }
        if unit.kind == .linear, unit.offset == 0 {
            let one = convert(1, from: unit, to: base)
            return "One \(unit.name.lowercased().singularised) is \(NumberFormat.plain(one)) \(base.name.lowercased())."
        }
        return "Measured in \(unit.dimension.lowercased()), against \(base.name.lowercased())."
    }
}

private extension String {
    /// Enough of a singular for "One kilometres" to read as "One kilometre".
    var singularised: String {
        if hasSuffix("ies") { return String(dropLast(3)) + "y" }
        if hasSuffix("ses") || hasSuffix("xes") || hasSuffix("zes") { return String(dropLast(2)) }
        if hasSuffix("s") && !hasSuffix("ss") { return String(dropLast()) }
        return self
    }
}
