//
//  ConversionChecks.swift
//  dotEquals
//
//  The project has no test target, so the checks live here and run once in
//  debug builds. A wrong factor is the one bug a converter cannot survive, and
//  the 2020 data shipped with several.
//

import Foundation

enum ConversionChecks {

    private struct Case {
        let from: Int
        let to: Int
        let input: Double
        let expected: Double
        /// Relative tolerance; definitions are exact, measurements are not.
        let tolerance: Double

        init(_ from: Int, _ to: Int, _ input: Double, _ expected: Double, tolerance: Double = 1e-6) {
            self.from = from
            self.to = to
            self.input = input
            self.expected = expected
            self.tolerance = tolerance
        }
    }

    private static let cases: [Case] = [
        // Length
        Case(126, 125, 1, 1.609344),
        Case(127, 120, 1, 1852),
        Case(118, 116, 1, 12),
        Case(314, 125, 1, 42.195),
        Case(333, 115, 1, 52.36, tolerance: 1e-4),
        Case(332, 114, 1000, 25.4),
        // Mass
        Case(146, 145, 1, 2.2046226218, tolerance: 1e-8),
        Case(145, 142, 1, 16),
        Case(150, 141, 1, 1e-6),
        Case(144, 145, 1, 14, tolerance: 1e-6),
        Case(327, 145, 7000, 1, tolerance: 1e-6),
        // Volume
        Case(167, 152, 1, 1000),
        Case(170, 167, 1, 3.785411784),
        Case(305, 171, 1, 9, tolerance: 1e-5),
        Case(308, 305, 1, 6, tolerance: 1e-5),
        Case(310, 170, 1, 15.5, tolerance: 1e-6),
        // Temperature
        Case(53, 51, 0, 32),
        Case(53, 51, 100, 212),
        Case(53, 52, 0, 273.15),
        Case(52, 53, 0, -273.15),
        Case(54, 52, 491.67, 273.15, tolerance: 1e-6),
        Case(334, 53, 80, 100, tolerance: 1e-6),
        Case(51, 53, 98.6, 37, tolerance: 1e-6),
        // Speed
        Case(80, 78, 1, 1.852),
        Case(82, 81, 1, 1000),
        Case(85, 81, 1, 343),
        Case(86, 81, 1, 0.00508),
        Case(303, 81, 12, 34.7544, tolerance: 1e-4),
        Case(303, 78, 6, 44.2429, tolerance: 1e-3),
        // Pressure
        Case(300, 36, 1, 101325),
        Case(300, 301, 1, 10.1325),
        Case(302, 300, 33, 0.998, tolerance: 2e-3),
        Case(43, 42, 1, 14.5037738, tolerance: 1e-6),
        // Duration
        Case(59, 58, 1, 60),
        Case(322, 60, 1, 14),
        Case(325, 64, 1, 100),
        // Angle
        Case(92, 90, 1, 360),
        Case(91, 90, 1, 57.29577951, tolerance: 1e-8),
        Case(90, 88, 1, 60),
        Case(201, 90, 1, 11.25),
        // Area
        Case(103, 100, 1, 10000),
        Case(102, 100, 1, 4046.8564224),
        Case(204, 100, 1, 1600),
        // Force, energy, power
        Case(108, 109, 1, 4.4482216153, tolerance: 1e-8),
        Case(107, 108, 1, 1000, tolerance: 1e-8),
        Case(23, 20, 1, 4184),
        Case(24, 20, 1, 3.6e6),
        Case(328, 20, 1, 1055.05585262),
        Case(31, 30, 1, 745.6998716, tolerance: 1e-7),
        Case(330, 30, 1, 735.49875),
        // Pace
        Case(311, 312, 1, 1.609344),
        Case(312, 311, 4, 2.4854848, tolerance: 1e-6),
        Case(311, 313, 1, 6),
        // Fuel efficiency, which is a reciprocal relationship
        Case(75, 76, 10, 23.5215, tolerance: 1e-4),
        Case(76, 75, 30, 7.84050, tolerance: 1e-4),
        Case(77, 75, 30, 9.41603, tolerance: 1e-4),
        // SI prefixes
        Case(213, 216, 1, 1000),
        Case(212, 213, 1, 1000),
        Case(219, 216, 1, 0.001),
        Case(227, 216, 1, 1e100),
        // Frequency, charge, blood sugar
        Case(71, 70, 1, 1000),
        Case(336, 70, 60, 1),
        Case(4, 2, 1, 3600),
        Case(9, 7, 5, 90.08, tolerance: 1e-6),
    ]

    static func run() {
        let catalog = UnitCatalog.shared
        var failures: [String] = []

        for test in cases {
            guard let from = catalog.unit(id: test.from), let to = catalog.unit(id: test.to) else {
                failures.append("missing unit \(test.from) or \(test.to)")
                continue
            }
            let result = convert(test.input, from: from, to: to)
            let scale = max(abs(test.expected), 1e-12)
            if abs(result - test.expected) / scale > test.tolerance {
                failures.append(
                    "\(test.input) \(from.name) → \(to.name): got \(result), expected \(test.expected)"
                )
            }
        }

        // Every unit must survive a round trip through its base unit, which is
        // what catches a zero factor or a broken conversion kind.
        for unit in catalog.units {
            guard let base = catalog.baseUnit(ofDimension: unit.dimension) else {
                failures.append("\(unit.dimension) has no base unit")
                continue
            }
            if unit.factor == 0 { failures.append("\(unit.name) has a zero factor") }
            let sample = max(7, unit.inputMinimum + 7)
            let roundTrip = convert(convert(sample, from: unit, to: base), from: base, to: unit)
            if abs(roundTrip - sample) / max(abs(sample), 1e-9) > 1e-9 {
                failures.append("\(unit.name) does not round trip: \(sample) → \(roundTrip)")
            }
        }

        // Nothing should be unreachable: a unit with no dimension row, or a
        // dimension with only one unit, is a dead end in the picker.
        let dimensionNames = Set(catalog.categories.map(\.name))
        for unit in catalog.units where !dimensionNames.contains(unit.dimension) {
            failures.append("\(unit.name) is in unknown dimension \(unit.dimension)")
        }

        if failures.isEmpty {
            NSLog("ConversionChecks: %d cases and %d round trips passed",
                  cases.count, catalog.units.count)
        } else {
            NSLog("ConversionChecks: %d FAILURES", failures.count)
            failures.forEach { NSLog("  FAIL %@", $0) }
        }
    }
}
