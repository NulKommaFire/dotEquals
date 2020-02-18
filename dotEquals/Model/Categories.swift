//
//  Categories.swift
//  dotEquals
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import Foundation

struct Categories {
    static let categories: [Category] = load("categoryData.json")
}

struct Category: Hashable, Codable, Identifiable {
    var id: Int
    var type: String
    var name: String
}
