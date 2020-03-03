//
//  FormattedNumber.swift
//  dotEquals
//
//  Created by Anders Munck on 29/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct FormattedNumber: View {
    var number:Double
    var symbol:String
    var preferredFontSize:Int
    var restrictSize:Bool
    let minimumFontSize:Int = 10
    let numbersAfterComma:Int = 2
    let fontSizeWidthRatio:Double = 20 / 12.5
    
    var body: some View {
        
            HStack(spacing:0) {
                
                if !self.restrictSize {
                    
                    GeometryReader { textArea in
                        VStack{
                            Text(self.getNumber(self.number, viewWidth: Int(textArea.size.width)))
                                .font(.system(size: CGFloat(self.getOptimalFontSize(self.number, viewWidth: Int(textArea.size.width)))))
                        }.frame(minWidth: 0, maxWidth: textArea.size.width, minHeight: 0, maxHeight: 32, alignment: .leading)
                    }
                    
                    Text(self.symbol)
                    
                } else {
                    
                    Text(self.symbol)
                    
                    GeometryReader { textArea in
                        VStack{
                            Text(String(format:"%.1f", self.number))
                                .font(.system(size: CGFloat(self.getOptimalFontSize(self.number, viewWidth: Int(textArea.size.width)))))
                        }.frame(minWidth: 0, maxWidth: textArea.size.width, minHeight: 0, maxHeight: 32, alignment: .trailing)
                    }
                }
                
            }.frame(minWidth:0, maxWidth: .infinity, alignment: .leading)
        
    }
    
    
    func getNumber(_ number: Double, viewWidth: Int) -> String {
        
        var returnNumber:String = ""
        
        // Get maximum possible number of digits in given width
        let fontWidth:Double = Double(preferredFontSize) / fontSizeWidthRatio
        let maxDigits:Int = Int(Double(viewWidth) / fontWidth)
        
        // Get needed number of digits for displaying number as-is
        let originalDigits:Int = String(number).count
        
        // Get exponent
        let scientificNumber:String = String(format:"%.1e", number) // Make number start with "E+" or "E-" and then number of exponents needed
        var position:Int = 0
        if number < 0 { position = 5 } else { position = 4 }
        let exponentString:String = String(scientificNumber.suffix(scientificNumber.count - position))
        let exponent = (Int(exponentString) ?? 0)
        
        // Get format needed
        if originalDigits <= maxDigits  { // Numbers that can be displayed as they are
            
            returnNumber = String(format:"%.\(numbersAfterComma)f", number)
            
        } else if abs(exponent) > 3 { // Numbers that need scientific notation to fit on screen
            
            var afterComma:Int = maxDigits - 7
            if afterComma < numbersAfterComma { afterComma = numbersAfterComma }
            returnNumber = String(format:"%.\(afterComma)e", number)
            print("0.1, 0.01, 0.001")
            
        } else if exponent <= 0 { // 0.1, 0.01, 0.001
            
            var afterComma:Int = maxDigits - 3
            if afterComma < numbersAfterComma { afterComma = numbersAfterComma }
            if afterComma >= 3 { afterComma = 3 }
            returnNumber = String(format:"%.\(afterComma)f", number)
            
        } else { // 1, 10, 100, 1000
            
            returnNumber = String(format:"%.\(numbersAfterComma)f", number)
            print("1, 10, 100, 1000")
        }
        
        
        if returnNumber == "" { returnNumber = "100" }
        
        return returnNumber
    }
    
    func getOptimalFontSize(_ number: Double, viewWidth: Int) -> Int {
        
        let displayValue:String = getNumber(number, viewWidth: viewWidth)
        
        var optimalFontSize = preferredFontSize
        
        let totalDigitsNeeded:Int = displayValue.count
        optimalFontSize = Int(Double(viewWidth / totalDigitsNeeded) * fontSizeWidthRatio)
            
        if optimalFontSize > preferredFontSize { optimalFontSize = preferredFontSize }
        if optimalFontSize < minimumFontSize { optimalFontSize = minimumFontSize }
        
        return optimalFontSize
    }
    
}

struct FormattedNumber_Previews: PreviewProvider {
    static var previews: some View {
        FormattedNumber(number: 100, symbol: "m", preferredFontSize: 13, restrictSize: false)    }
}
