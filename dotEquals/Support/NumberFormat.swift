//
//  NumberFormat.swift
//  dotEquals
//
//  A converter is only as good as the number it shows. These rules keep the
//  readout honest: enough digits to be useful, never so many that the screen
//  becomes a wall of noise.
//

import Foundation

enum NumberFormat {

    /// The main readout. Scales the number of decimals to the magnitude, and
    /// falls back to scientific notation at the extremes.
    static func display(_ value: Double, compact: Bool = false) -> String {
        guard value.isFinite else { return "—" }
        let magnitude = abs(value)

        if magnitude == 0 { return "0" }
        if magnitude >= 1e9 || magnitude < 1e-4 {
            return scientific(value, digits: compact ? 3 : 4)
        }

        let decimals: Int
        switch magnitude {
        case 1e6...: decimals = 0
        case 1000...: decimals = compact ? 0 : 1
        case 100...: decimals = 1
        case 10...: decimals = 2
        case 1...: decimals = compact ? 2 : 3
        case 0.01...: decimals = 4
        default: decimals = 6
        }
        return grouped(value, decimals: decimals)
    }

    /// A plain number for inline prose, with the trailing zeroes trimmed.
    static func plain(_ value: Double) -> String {
        guard value.isFinite else { return "—" }
        if value == value.rounded(), abs(value) < 1e15 {
            return grouped(value, decimals: 0)
        }
        return display(value)
    }

    /// What goes into the text field when the user starts typing.
    static func editable(_ value: Double) -> String {
        guard value.isFinite else { return "" }
        if value == value.rounded(), abs(value) < 1e9 {
            return String(Int(value))
        }
        return String(format: "%g", value)
    }

    static func grouped(_ value: Double, decimals: Int) -> String {
        let formatter = cachedFormatter
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = decimals
        return formatter.string(from: value as NSNumber) ?? String(value)
    }

    static func scientific(_ value: Double, digits: Int) -> String {
        var text = String(format: "%.\(digits)g", value)
        // 1.23e+09 reads better as 1.23 × 10⁹
        if let eIndex = text.firstIndex(where: { $0 == "e" || $0 == "E" }) {
            let mantissa = String(text[text.startIndex..<eIndex])
            var exponent = String(text[text.index(after: eIndex)...])
            if exponent.hasPrefix("+") { exponent.removeFirst() }
            let negative = exponent.hasPrefix("-")
            if negative { exponent.removeFirst() }
            while exponent.count > 1 && exponent.hasPrefix("0") { exponent.removeFirst() }
            let superscripts = exponent.compactMap { superscript(for: $0) }
            text = "\(mantissa)×10\(negative ? "⁻" : "")\(String(superscripts))"
        }
        return text
    }

    private static func superscript(for digit: Character) -> Character? {
        let table: [Character: Character] = [
            "0": "⁰", "1": "¹", "2": "²", "3": "³", "4": "⁴",
            "5": "⁵", "6": "⁶", "7": "⁷", "8": "⁸", "9": "⁹",
        ]
        return table[digit]
    }

    private static let cachedFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = true
        return formatter
    }()
}

/// Kitchen measures are written as fractions, not decimals. The data has said
/// so since 2020 (`inputView: "Fraction"`) and nothing ever read it.
enum FractionFormat {

    /// Eighths cover every measure a recipe uses, and thirds cover the rest.
    private static let denominators = [2, 3, 4, 8]

    private static let glyphs: [String: String] = [
        "1/2": "½", "1/3": "⅓", "2/3": "⅔", "1/4": "¼", "3/4": "¾",
        "1/8": "⅛", "3/8": "⅜", "5/8": "⅝", "7/8": "⅞",
    ]

    /// Formats a value as a mixed fraction when one lands close enough to be
    /// honest, and as a decimal when it does not.
    static func display(_ value: Double) -> String {
        guard value.isFinite, value >= 0 else { return NumberFormat.display(value) }
        if value >= 100 { return NumberFormat.display(value) }

        let whole = floor(value)
        let remainder = value - whole

        if remainder < 0.02 {
            return whole == 0 ? "0" : NumberFormat.grouped(whole, decimals: 0)
        }

        var best: (numerator: Int, denominator: Int, error: Double)?
        for denominator in denominators {
            let numerator = (remainder * Double(denominator)).rounded()
            guard numerator > 0, numerator < Double(denominator) else { continue }
            let error = abs(remainder - numerator / Double(denominator))
            if best == nil || error < best!.error {
                best = (Int(numerator), denominator, error)
            }
        }

        // More than a 2% miss and a fraction would be a lie about precision.
        guard let fraction = best, fraction.error < 0.02 else {
            return NumberFormat.display(value)
        }

        let key = "\(fraction.numerator)/\(fraction.denominator)"
        let glyph = glyphs[key] ?? key
        if whole == 0 { return glyph }
        return "\(NumberFormat.grouped(whole, decimals: 0))\(glyph)"
    }
}
