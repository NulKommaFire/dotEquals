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
    
    if inputUnit.dimension != "Temperature" {
        convertedValue = inputValue * (inputUnit.factor / outputUnit.factor) + (inputUnit.offset - outputUnit.offset)
    } else if inputUnit.offset < outputUnit.offset {
        convertedValue = (inputValue - (outputUnit.factor / inputUnit.factor) * (outputUnit.offset - inputUnit.offset)) * inputUnit.factor / outputUnit.factor + 0
    } else if inputUnit.offset > outputUnit.offset {
        convertedValue = (inputValue - 0 ) * inputUnit.factor / outputUnit.factor + (inputUnit.factor / outputUnit.factor) * (inputUnit.offset - outputUnit.offset)
    }
    
    return convertedValue
}
