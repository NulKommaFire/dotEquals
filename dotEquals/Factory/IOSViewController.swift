//
//  IOSViewController.swift
//  dotEquals
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

class IOSViewController: ObservableObject {

    // Data
    let categoryData:[Category] = Categories.categories
    let unitData:[Unit] = Units.units
    let menu:[MenuItem] = Menu.items
    
    
    
    
    // INPUT VARIABLES //
    
    // Main menu input
    @Published var selectedMenu:MenuItem = Menu.items[0] {
        didSet { if selectedMenu.id == 1 { initializeConversionView() } else if selectedMenu.id == 2 { initializeConversionView() } else { print("!! selectedMenu: MENU NOT FOUND") } }
    }
    
    // Picker input.
    // The arrays these index into are rebuilt as the user moves around, so every
    // lookup is bounds-checked: an unguarded subscript here was a crash source.
    @Published var selectedCategoryIndex:Int = 0 {
        didSet {
            guard categories.indices.contains(selectedCategoryIndex) else { return }
            selectedCategoryActions(categories[selectedCategoryIndex].id)
        }
    }
    
    // MARK: ActivityView Master for updating view
    @Published var selectedInputUnitIndex:Int = 0 {
        didSet {
            guard inputUnits.indices.contains(selectedInputUnitIndex) else { return }
            selectedInputUnitActions(inputUnits[selectedInputUnitIndex].id)
        }
    }
    
    // MARK: ConversionView Master for updating view
    @Published var selectedOutputUnitIndex:Int = 0 {
        didSet {
            guard outputUnits.indices.contains(selectedOutputUnitIndex) else { return }
            selectedOutputUnitActions(outputUnits[selectedOutputUnitIndex].id)
        }
    }
    
    // Picker arrays
    @Published var categories:[Category] = []
    @Published var inputUnits:[Unit] = []
    @Published var outputUnits:[Unit] = []
    
    // Picker selected objects
    @Published var selectedCategory:Category = Categories.categories[0]
    @Published var selectedInputUnit:Unit = Units.units[0]
    @Published var selectedOutputUnit:Unit = Units.units[0]
    
    // inputValue input
    @Published var inputValue:Double = 1 { didSet { if inputValue < selectedInputUnit.inputMinimum { inputValue = selectedInputUnit.inputMinimum } } }
    @Published var inputValueDelta:Int = 0 // Value increasing or decreasing. Used for Arrow animation.
    @Published var switchUnits:Bool = false { didSet { if switchUnits == true {switchUnitsActions()} }}
    
    // Input picker overlay
    @Published var inputValueString:String = "" { didSet {
        let tempValueString = inputValueString.replacingOccurrences(of: ",", with: ".")
        self.inputValue = (tempValueString as NSString).doubleValue } } // Text value input.
    @Published var showInputValue:Bool = true // Show inputValueTextfield in front of the Picker. Set to false when using picker.
    @Published var showInputTextfield:Bool = false { didSet { if showInputTextfield == true { inputValueString = "" } } } // Show the text-input overlay. Set to true when entering numbers manually
    
    // Output picker overlay
    @Published var outputValueString:String = "" { didSet { self.inputValue = (outputValueString as NSString).doubleValue }}
    @Published var showOutputValue:Bool = true // Set to false when using picker
    @Published var showOutputTextfield:Bool = false
    
    // Search result
    @Published var searchResultID:Int = 0 { didSet { if searchResultID != 0 {searchResultActions(searchResultID) }}}

    
    
    // INITIALIZE FUNCTIONS //
    
    init() {
        print("\ninit()")
        let initialSelectedMenu = 0
        print("- selectedMenu = \(menu[initialSelectedMenu].name)")
        selectedMenu = menu[initialSelectedMenu]
    }
    
    // ConversionView
    func initializeConversionView() {
        print("\ninitializeConversionView()")
        
        
        // Filter categories to current view
        categories = categoryData.filter{ $0.type.contains(selectedMenu.categoryFilter)}
        categories.sort { $0.name < $1.name }
        print("- categories[\(categories.count)]")
        
        // Prepare view depending on whether it is "conversion" or "activity"
        // Conversion: Initialized by setting searchResultID
        // Activity: Initialized by setting selectedCategoryIndex
        if selectedMenu.categoryFilter == "dimension" {
            
            // Check for saved default unit
            let defaultUnitID = UserDefaults.standard.integer(forKey: "savedInputUnitID")
            
            // Check if unit exists, and set searchResult
            if let tempUnitIndex = unitData.firstIndex(where: { $0.id == defaultUnitID } ) {
                print("- searchResultID = \(unitData[tempUnitIndex].id) (restored from UserDefaults)")
                searchResultID = unitData[tempUnitIndex].id
            } else {
                print("- searchResultID = 53 (no saved unit, falling back to the default)")
                searchResultID = 53
            }
            
        } else if selectedMenu.categoryFilter == "activity" {
            
            // Check for saved activity
            let activityID = UserDefaults.standard.integer(forKey: "selectedActivityID")
            
            // Check if activity exists
            if let tempActivityIndex = categories.firstIndex(where: { $0.id == activityID } ) {
                print("- selectedCategoryIndex = \(tempActivityIndex) (\(categories[tempActivityIndex].name))")
                selectedCategoryIndex = tempActivityIndex
            } else {
                print("- selectedCategoryIndex = 0 (\(categories[0].name)) - default")
                selectedCategoryIndex = 0
            }
        } else {
            print("! Neither 'conversion' or 'activity' worked")
        }
    }
    
    // Picked a searchResult
    func searchResultActions(_ searchResultUnitID:Int) {
        print("\nsearchResultActions()")
        
        // Find initial unit from input ID
        let searchResultUnit:Unit = findUnitFromID(searchResultUnitID)
        print("- searchResultUnit = \(searchResultUnit.name) (ID = \(searchResultUnit.id), Dimension = \(searchResultUnit.dimension))")
        
        // Set Category.
        // `categories` is the filtered + name-sorted list the picker shows, so the
        // index has to be found in it. Looking it up in `categoryData` returned an
        // index into a different array and selected the wrong category.
            if let categoryIndex:Int = categories.firstIndex(where: { $0.name == searchResultUnit.dimension }) {
                print("- selectedCategoryIndex = \(categoryIndex) (name = \(categories[categoryIndex].name))")
                selectedCategoryIndex = categoryIndex
            } else {
                print("!! Did not find categoryIndex from searchResultUnit. selectedCategoryIndex = 0")
                selectedCategoryIndex = 0
            }
        
    }
    
    func switchUnitsActions() {
        if let inputUnitIndex = inputUnits.firstIndex(where: { $0.id == selectedOutputUnit.id }) {
            switchUnits = false
            inputValue = convertUnit(inputValue, inputUnit: selectedInputUnit, outputUnit: selectedOutputUnit)
            selectedInputUnitIndex = inputUnitIndex
        }
        
    }
    
    
    
    // USER ACTION FUNCTIONS //
    
    // Picked a category
    func selectedCategoryActions(_ selectedCategoryID: Int) {
        print("\nselectedCategoryActions()")
        
        // Update selectedCategory
        selectedCategory = findCategoryFromID(selectedCategoryID)
        
        print("- selectedCategory = \(selectedCategory.name) (\(selectedCategoryIndex) of [0-\(categories.count-1)], count = \(categories.count))")
        
        // Create list of units in category
        if selectedMenu.categoryFilter == "dimension" {
            
            // If dimensions, create list of units in that dimension
            self.inputUnits = self.unitData.filter{ $0.dimension.contains(selectedCategory.name)}
            self.inputUnits.sort { $0.factor > $1.factor }
            
            // Save category selection for next time
            UserDefaults.standard.set(selectedCategoryID, forKey: "selectedDimensionID")
            
        } else if selectedMenu.categoryFilter == "activity" {
            
            // If activity, create list of inputUnits under that activity
            self.inputUnits = self.unitData.filter{ $0.activity.contains(selectedCategory.name)}
            self.inputUnits.sort { $0.name < $1.name }
            
            // Save category for next time
            UserDefaults.standard.set(selectedCategoryID, forKey: "selectedActivityID")
            
        } else {
            print("! selectedCategoryActions: No input units found")
        }
        print("- inputUnits[\(inputUnits.count)]")
        
        // Update selectedInputUnitIndex
        if searchResultID == 0 {
            let tempUnitIndex = findBaseUnitIndex(inputUnits)
            print("- selectedInputUnitIndex = \(tempUnitIndex) - Category default unit")
            if tempUnitIndex != selectedInputUnitIndex {
                selectedInputUnitIndex = tempUnitIndex
            }
        } else {
            let tempUnitIndex = findUnitIndexFromID(searchResultID, inputArray: inputUnits)
            print("- selectedInputUnitIndex = \(tempUnitIndex) - Via searchResult")
            selectedInputUnitIndex = tempUnitIndex
        }
    }
    
    // Picked an inputUnit
    func selectedInputUnitActions(_ selectedInputUnitID: Int) {
        print("\nselectedInputUnitActions()")
        
        // Set searchResult to 0
        if searchResultID != 0 { searchResultID = 0 }
        
        // Save selection for next time app opens
        UserDefaults.standard.set(selectedInputUnitID, forKey: "savedInputUnitID")
        
        // Update inputUnit
        selectedInputUnit = findUnitFromID(selectedInputUnitID)
        print("- selectedInputUnit = \(selectedInputUnit.name) (\(selectedInputUnitIndex) of [0-\(inputUnits.count-1)], count = \(inputUnits.count))")
        
        // Update inputvalue if it is below inputUnit minimum
        if inputValue < selectedInputUnit.inputMinimum { inputValueString = String(selectedInputUnit.inputMinimum) }
        
        // Show InputValueTextfield again
        showInputValue = true
        
        // Create array of OutputUnits that doesn't include input unit
        outputUnits = inputUnits.filter { $0.id != selectedInputUnit.id && $0.dimension == selectedInputUnit.dimension }
        self.outputUnits.sort { $0.factor > $1.factor }
        print("- outputUnits[\(outputUnits.count)]")
        
        // Find closest outputUnit
        let tempOutputUnitID = findClosestUnitID(inputUnit: selectedInputUnit, unitsArray: outputUnits)
        
        // Find index of outputUnit and update Picker
        let tempOutputUnitIndexWrapped:Int? = outputUnits.firstIndex { $0.id == tempOutputUnitID }
        if let tempOutputUnitIndex = tempOutputUnitIndexWrapped, selectedOutputUnitIndex != tempOutputUnitIndex {
            print("- selectedOutputUnitIndex = \(tempOutputUnitIndex) of \(outputUnits.count)")
            selectedOutputUnitIndex = tempOutputUnitIndex
        } else {
            print("!! selectedInputUnitActions: No outputUnit found. Setting to 0")
            selectedOutputUnitIndex = 0
        }
    }
    
    // Picked an outputUnit
    func selectedOutputUnitActions(_ selectedOutputUnitID: Int) {
        print("\nselectedOutputUnitActions()")
        
        selectedOutputUnit = findUnitFromID(selectedOutputUnitID)
        print("- selectedOutputUnit = \(selectedOutputUnit.name) (\(selectedOutputUnitIndex) of \(outputUnits.count))")
        showOutputValue = true
        print("-------------------")
        print(" View state")
        print("-------------------")
        print("Category = \(selectedCategory.name) (\(selectedCategoryIndex + 1) of \(categories.count))")
        print("inputUnit = \(selectedInputUnit.name) (\(selectedInputUnitIndex + 1) of \(inputUnits.count))")
        print("outputUnit = \(selectedOutputUnit.name) (\(selectedOutputUnitIndex + 1) of \(outputUnits.count))")
        print("inputValue = \(inputValue)")
        print("-------------------")
    }
    
    
    
    
    
    // CONVERSION FUNCTIONS //
    
    func formatInputValue(_ inputValue: Double) -> String {
        let formattedInputValue = String(format: "%.1f", inputValue)
        
        return formattedInputValue
    }
    
    func formatOutputValue(_ outputValue: Double, viewWidth: Int, viewHeight: Int) -> String {
        
        guard viewWidth > 0 else { return String(format: "%.2f", outputValue) }
        let aspectRatio:Double = Double(viewHeight) / Double(viewWidth)
        
        //let availableDigits:Int = Int(viewWidth / 6)
        
        var formatDecimal = "%.1f"
        var formatScientific = "%.1g"
        
        if aspectRatio < 1 { // Device is horizontal
            formatDecimal = "%.2f"
            formatScientific = "%.7g"
        } else {
            formatDecimal = "%.2f"
            formatScientific = "%.2g"
        }
    
        var formattedOutputValue = ""
        
        if abs(outputValue) >= 0.1 && abs(outputValue) < 100000 {
            formattedOutputValue = String(format: formatDecimal, outputValue)
        } else {
            formattedOutputValue = String(format: formatScientific, outputValue)
        }
        
        return formattedOutputValue
        
    }
    
    // SHARED FUNCTIONS //
    
    // Find a unit from ID
    func findUnitFromID(_ unitID:Int) -> Unit {
        if let unitIndex:Int = unitData.firstIndex(where: { $0.id == unitID }) {
            return unitData[unitIndex]
        } else {
            print("!! Unit ID(\(unitID)) not found in units")
            return unitData[0]
        }
    }
    
    // Find a category from ID
    func findCategoryFromID(_ categoryID:Int) -> Category {
        if let categoryIndex:Int = categoryData.firstIndex(where: { $0.id == categoryID }) {
            return categoryData[categoryIndex]
        } else {
            print("!! findCategoryFromID: Category ID not found in categories")
            return categoryData[0]
        }
    }
    
    // Find a category for a Unit
    func findCategoryFromUnit(_ inputUnit:Unit) -> Category {
        if let categoryIndex:Int = categoryData.firstIndex(where: { $0.name == inputUnit.category }) {
            return categoryData[categoryIndex]
        } else {
            print("!! findCategoryFromUnit: Unit.category not found in categories")
            return categoryData[0]
        }
    }
    
    // Find category Index from ID
    func findCategoryIndexFromID(_ categoryID:Int, inputArray:[Category]) -> Int {
        if let categoryIndex:Int = inputArray.firstIndex(where: { $0.id == categoryID }) {
            return categoryIndex
        } else {
            print("!! findCategoryIndexFromID: category ID(\(categoryID)) not found in categories. Setting Index to 0")
            return 0
        }
    }
    
    func findUnitIndexFromID(_ unitID:Int, inputArray:[Unit]) -> Int {
        if let unitIndex:Int = inputArray.firstIndex(where: { $0.id == unitID }) {
            return unitIndex
        } else {
            print("!! findUnitIndexFromID: unitID (\(unitID)) not found in inputArray. Reverting to 0")
            return 0
        }
    }
    
    func findClosestUnitID(inputUnit:Unit, unitsArray:[Unit]) -> Int {
        
        // Ensure index variable is 0
        var returnUnitIndex = 0
        
        // Create array sorted by factor
        var sortedUnitsArray = unitsArray
        sortedUnitsArray.sort { $0.factor > $1.factor }
        
        // remove units from same system and update array if any left
        var filteredUnitsArray = sortedUnitsArray
        if inputUnit.system.contains("SI") { filteredUnitsArray = filteredUnitsArray.filter{ !$0.system.contains("SI")} }
        if inputUnit.system.contains("Metric") { filteredUnitsArray = filteredUnitsArray.filter{ !$0.system.contains("Metric")} }
        if inputUnit.system.contains("US") { filteredUnitsArray = filteredUnitsArray.filter{ !$0.system.contains("US")} }
        if inputUnit.system.contains("Imperial") { filteredUnitsArray = filteredUnitsArray.filter{ !$0.system.contains("Imperial")} }
        //print("findClosestUnitID: Units left \(filteredUnitsArray.count)")
        
        if filteredUnitsArray.count > 1 { sortedUnitsArray = filteredUnitsArray }
        
        
        // Find the first unit that has a smaller factor than the input unit
        let returnUnitIndexWrapped:Int? = sortedUnitsArray.firstIndex { $0.factor <= inputUnit.factor }
        
        if let unitIndex = returnUnitIndexWrapped {
            if unitIndex == 0 {
                // The unit is the first in the array, so no reason to look for an earlier one
                returnUnitIndex = 0
            } else if unitIndex >= 1 {
                // The unit is not the first in the array, so check if the one before or after is closest in factor
                let unitFactor = inputUnit.factor
                let smallerUnitFactor = sortedUnitsArray[unitIndex].factor
                let largerUnitFactor = sortedUnitsArray[unitIndex-1].factor
                
                let deltaToSmallerUnit:Double = unitFactor / smallerUnitFactor
                let deltaToLargerUnit:Double = largerUnitFactor / unitFactor
                
                if deltaToSmallerUnit > deltaToLargerUnit {
                    // Larger unit is closest
                    returnUnitIndex = unitIndex - 1
                } else {
                    // Smaller unit is closest
                    returnUnitIndex = unitIndex
                }
            } else {
                print("!! selectInputUnitActions: no selectedOutputUnit found")
            }
        } else {
            // Select smallest outputUnit
            returnUnitIndex = sortedUnitsArray.count - 1 // Subtract one because index start at 0
        }
        
        // Find ID of closest unit
        guard sortedUnitsArray.indices.contains(returnUnitIndex) else { return inputUnit.id }
        let returnUnitID = sortedUnitsArray[returnUnitIndex].id
        
        return returnUnitID
    }
    
    // Find the baseunit index in an array of units
    func findBaseUnitIndex(_ unitsArray:[Unit]) -> Int {
        if let tempUnitIndex = unitsArray.firstIndex(where: { $0.baseunit }) {
            return tempUnitIndex
        } else {
            print("!! findDefaultUnitIndex: No default unit found for \(unitsArray.first?.category ?? "empty array")")
            return 0
        }
    }
    
}

