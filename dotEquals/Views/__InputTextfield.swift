//
//  __InputTextfield.swift
//  dotEquals
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct __InputTextfield: View {
    
    @Binding var showTextfield:Bool
    @Binding var inputValueString:String
    
    var body: some View {
        TextField("", text: self.$inputValueString){
            self.showTextfield = false
        }
        .introspectTextField { textField in
            textField.becomeFirstResponder()
        }
        .frame(height: 32)
        .frame(minWidth: 0, maxWidth: .infinity, alignment: .bottomTrailing)
        .keyboardType(.decimalPad)
    }
}

/*struct __InputTextfield_Previews: PreviewProvider {
    static var previews: some View {
        __InputTextfield()
    }
}*/
