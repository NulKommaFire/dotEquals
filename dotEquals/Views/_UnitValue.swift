//
//  _UnitValue.swift
//  dotEquals
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct _UnitValue: View {
    @Binding var searchResultID:Int
    @Binding var showTextfield:Bool
    @Binding var inputValueString:String
    var inputValueText:String
    var inputValue:Double
    var selectedUnit:Unit
    var acceptInput:Bool
    
    
    var body: some View {
        //GeometryReader { geometry in
           HStack {
                if acceptInput { Spacer() }
                ZStack {
                    
                    Text("\(self.inputValueText)").opacity(showTextfield ? 0.0 : 1.0 )
                    .frame(height: 32)
                        .font(.title)
                    
                    if showTextfield {
                        __InputTextfield(
                            showTextfield: self.$showTextfield,
                            inputValueString: self.$inputValueString
                        )
                    }
                }
                Text("\(self.selectedUnit.symbol)")
                if !acceptInput { Spacer() }
            }
            .padding()
            .frame(height: 32)
            .frame(minWidth: 0, maxWidth: .infinity)
            .background(Color.dotBackgroundFocus)
            .onTapGesture {
                if self.acceptInput { self.showTextfield = true }
                else {
                    self.searchResultID = self.selectedUnit.id
                    self.inputValueString = String(self.inputValue)}
            }
            
        //}
    }
    
    func getOptimalFontSize(_ digits: Int, viewWidth: Int, preferredSize: Int, minimumSize: Int) -> Int {
        
        let fontSizeWidthRatio:Double = 20 / 12.5 // Estimated average
        var optimalSize = preferredSize
        
        optimalSize = Int(Double(viewWidth / digits) * fontSizeWidthRatio)
            
        if optimalSize > preferredSize { optimalSize = preferredSize }
        if optimalSize <= minimumSize { optimalSize = minimumSize }
        
        return optimalSize
    }
    
}

/*struct InputValueTextfield_Previews: PreviewProvider {
    @Binding var showTextfield:Bool
    
    static var previews: some View {
        InputValueTextfield()
    }
}*/
