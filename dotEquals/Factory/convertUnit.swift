//
//  convertUnit.swift
//  dotEquals
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import Foundation

func convertUnit(_ inputValue: Double, inputUnit: Unit, outputUnit: Unit) -> Double {
    
    var convertedValue:Double = 0
    
    if inputUnit.conversionType != outputUnit.conversionType {
        print("!! convertUnit - Units with mismatched conversionTypes")
    }
    
    
    if inputUnit.conversionType == "Linear" {
        
        // Convert units without offset
        convertedValue = inputValue * (inputUnit.factor / outputUnit.factor)
        
    } else if inputUnit.conversionType == "Temperature" {
        
        // Adjust inputValue if Kelvin
        if inputUnit.name == "Kelvin" { convertedValue -= 273.15 }

        // Linear conversion with offset
        if inputUnit.factor != 1 { // Check if Fahrenheit or Rankine

            convertedValue = (inputValue - (outputUnit.factor / inputUnit.factor) * (outputUnit.offset - inputUnit.offset)) * inputUnit.factor / outputUnit.factor + 0
            
            if outputUnit.factor != 1 { }
            
        } else if inputUnit.factor == 1 { // Check if Kelvin or Celsius

            convertedValue = (inputValue - 0 ) * inputUnit.factor / outputUnit.factor + (inputUnit.factor / outputUnit.factor) * (inputUnit.offset - outputUnit.offset)
            
        } else {
            print("!! convertUnit - Temperature units not accounted for in conversion")
        }
        
        // Adjust outputValue if Rankine
        if outputUnit.name == "Rankine" { convertedValue += 0 }
        
    } else if inputUnit.conversionType == "Array" {
        
        
        
    } else {
        
        print("!! convertUnit - No conversionType match!")
        
    }
    
    /*if inputUnit.dimension != "Temperature" {
        convertedValue = inputValue * (inputUnit.factor / outputUnit.factor) + (inputUnit.offset - outputUnit.offset)
    } else if inputUnit.offset < outputUnit.offset {
        convertedValue = (inputValue - (outputUnit.factor / inputUnit.factor) * (outputUnit.offset - inputUnit.offset)) * inputUnit.factor / outputUnit.factor + 0
    } else if inputUnit.offset > outputUnit.offset {
        convertedValue = (inputValue - 0 ) * inputUnit.factor / outputUnit.factor + (inputUnit.factor / outputUnit.factor) * (inputUnit.offset - outputUnit.offset)
    }*/
    
    return convertedValue
}
