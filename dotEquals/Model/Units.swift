//
//  Units.swift
//  dotEquals
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import Foundation

struct Units {
    static let units: [Unit] = load("unitData.json")
}

struct Unit: Hashable, Codable, Identifiable {
    var id: Int
    var category: String
    var dimension: String
    var name: String
    var description: String
    var symbol: String
    var baseunit: Bool
    var system: String
    var activity: String
    var AppleMethod: String
    var AppleDimension: String
    var AppleNative: Bool
    var factor: Double
    var offset: Double
    var inputMinimum: Double
    var inputStep: Double
    var inputView: String
    var conversionType: String

    /// Only the handful of units that follow a power law (the Beaufort scale)
    /// carry this, so it stays optional and absent from the rest of the data.
    var exponent: Double?

    /// The activities this unit belongs to, as a list rather than a string.
    var activities: [String] {
        activity.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    /// The measuring systems this unit belongs to (SI, Metric, Imperial, US…).
    var systems: [String] {
        system.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    /// True for the cooking measures people write as ¾ rather than 0.75.
    var prefersFractions: Bool { inputView == "Fraction" }
}
