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
        
        if (inputUnit.factor == outputUnit.factor) || (inputUnit.offset == outputUnit.offset) {
            
            // Convert between Kelvin/Celsius, Rankine/Fahrenheit, or Kelvin/Rankine (linear conversion)
            convertedValue = inputValue * (inputUnit.factor / outputUnit.factor) + (inputUnit.offset - outputUnit.offset)
        
        } else if inputUnit.name == "Fahrenheit" {
            
            // Convert from Fahrenheit to Celsius/Kelvin
            convertedValue = (inputValue - 32) * 5/9
            
            if outputUnit.name == "Kelvin" { convertedValue += 273.15 }
            
        } else if inputUnit.name == "Rankine" {
            
            // convert from Rankine to Celsius
            convertedValue = (inputValue - (outputUnit.factor / inputUnit.factor) * (outputUnit.offset - inputUnit.offset)) * 5/9 // If Fahrenheit uses offset to Kelvin (255,372), then this version gives the 32 in above calculation.
            
        } else if inputUnit.name == "Celsius" {
            
            // Convert from Celsius to Fahrenheit
            convertedValue = inputValue * (inputUnit.factor / outputUnit.factor) + 32
            
            if outputUnit.name == "Rankine" { convertedValue += 491.67 - 32 }
            
        } else if inputUnit.name == "Kelvin" {
            
            // Convert from Kelving to Fahrenheit
            convertedValue = (inputValue - 273.15) * 9/5 + 32
            
        } else {
            print("!! convertUnit - No temperature conversion found")
        }
        
        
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
