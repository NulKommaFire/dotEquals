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
    @Binding var switchUnits:Bool
    @Binding var showTextfield:Bool
    @Binding var inputValueString:String
    var inputValueText:String
    var inputValue:Double
    var selectedUnit:Unit
    var acceptInput:Bool
    var selectedMenu:MenuItem
    
    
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
                else { self.switchUnits = true }
            }
            
        //}
    }
    
    
}

/*struct InputValueTextfield_Previews: PreviewProvider {
    @Binding var showTextfield:Bool
    
    static var previews: some View {
        InputValueTextfield()
    }
}*/
