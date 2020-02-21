//
//  WatchViewController.swift
//  dotEquals
//
//  Created by Anders Munck on 19/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

class WatchViewController: ObservableObject {
    
    // Data
    var activityList = Categories.categories.filter { $0.type == "activity" }
    let unitData = Units.units
    
    // User input
    @Published var selectedActivity:Category = Categories.categories[0] { didSet { selectedActivityDimensions = createSelectedActivityDimensions(activity: selectedActivity) } }
    @Published var selectedActivityDimensions:[String] = [String]()
    @Published var selectedActivityDimension:String = "" { didSet { selectedActivityDimensionUnits = createSelectedActivityDimensionUnits(activity: selectedActivity.name, dimension: selectedActivityDimension) }}
    @Published var selectedActivityDimensionUnits:[Unit] = []
    @Published var selectedActivityDimensionUnit:Unit = Units.units[0]
    
    init() {
        activityList.sort { $0.name < $1.name }
    }
    
    
    func createSelectedActivityDimensions (activity: Category) -> [String] {
        
        // Find all unit in activity
        let activityUnits:[Unit] = Units.units.filter { $0.activity.contains(activity.name) }
        
        // Extract all dimensions used
        var unitDimensions:[String] = []
        for unit in activityUnits {
            unitDimensions.append(unit.dimension)
        }
        
        // Remove duplicates and sort array
        let uniqueDimensions = Set(unitDimensions)
        var sortedDimensions:[String] = Array(uniqueDimensions)
        sortedDimensions.sort { $0 < $1 }
        print(sortedDimensions.count)
        return sortedDimensions
    }
    
    func createSelectedActivityDimensionUnits (activity: String, dimension: String) -> [Unit] {
        
        // Find all unit in activity and dimension
        var dimensionUnits:[Unit] = Units.units.filter { $0.activity.contains(activity) && $0.dimension.contains(dimension) }
        
        dimensionUnits.sort { $0.factor < $1.factor }
        
        return dimensionUnits
    }
    
}
