//
//  Converter.swift
//  dotEquals
//
//  Every unit knows how to turn its own value into the dimension's base unit
//  and back again. Converting is then always the same two steps, which is what
//  replaced the old per-unit branch tree for temperature.
//

import Foundation

enum ConversionKind: String {
    /// value × factor, with an optional offset to absolute zero.
    case linear = "Linear"
    /// Same arithmetic as linear; kept apart so temperature can be recognised.
    case temperature = "Temperature"
    /// Reciprocal, as in miles per gallon against litres per 100 km.
    case inverse = "Inverse"
    /// Power law, as in the Beaufort scale: 0.836 × B^1.5 m/s.
    case power = "Power"
}

extension Unit {

    var kind: ConversionKind { ConversionKind(rawValue: conversionType) ?? .linear }

    /// This unit's value expressed in its dimension's base unit.
    func toBase(_ value: Double) -> Double {
        switch kind {
        case .linear, .temperature:
            return (value + offset) * factor
        case .inverse:
            guard value != 0 else { return .infinity }
            return factor / value
        case .power:
            return factor * pow(max(0, value), exponent ?? 1)
        }
    }

    /// A base-unit value expressed in this unit.
    func fromBase(_ base: Double) -> Double {
        switch kind {
        case .linear, .temperature:
            return base / factor - offset
        case .inverse:
            guard base != 0 else { return .infinity }
            return factor / base
        case .power:
            return pow(max(0, base) / factor, 1 / (exponent ?? 1))
        }
    }
}

/// Converts between two units of the same dimension.
func convert(_ value: Double, from input: Unit, to output: Unit) -> Double {
    guard input.dimension == output.dimension else { return value }
    if input.id == output.id { return value }
    let result = output.fromBase(input.toBase(value))
    return result.isFinite ? result : 0
}
