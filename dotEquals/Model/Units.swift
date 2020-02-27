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
    var activity:String
    var AppleMethod: String
    var AppleDimension: String
    var AppleNative: Bool
    var factor: Double
    var offset: Double
    var inputMinimum: Double
    var inputStep: Double
    var inputView: String
    var conversionType: String
    
    /*enum System: String, CaseIterable, Codable, Hashable {
        case metric = "Metric"
        case imperial = "Imperial"
        case us = "US"
        case other = "Other"
    }*/
    
}
