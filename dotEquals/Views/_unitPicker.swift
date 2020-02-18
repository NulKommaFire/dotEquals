//
//  _unitPicker.swift
//  dotEquals
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct _unitPicker: View {
    @Binding var selectedUnitIndex:Int
    @Binding var showValue:Bool
    var unitList:[Unit]
    var pickerID:Int // Hack to get picker to reload data. When ID changes, picker reloads data.
    
    var body: some View {
        
        Picker(selection: self.$selectedUnitIndex, label: Text("Select Unit")) {
            ForEach(0 ..< self.unitList.count, id: \.self) {
                Text("\(self.unitList[$0].name)") //.alignmentGuide(.leading, computeValue: { d in d[.leading] })
            }
        }
        .labelsHidden()
        .pickerStyle(WheelPickerStyle())
        //.scaledToFill()
        .frame(minWidth: 0, maxWidth: .infinity)
        .gesture(
            DragGesture() // Show or hide the input text field and remove the keyboard if it is enabled
                .onEnded { _ in
                    self.showValue = true
            }
            .onChanged { _ in
                self.showValue = false
            }
        )
        .id(pickerID)
        .clipped()
        
    }
}

/*struct InputPicker_Previews: PreviewProvider {
 static var previews: some View {
 InputPicker(conversion: $Conversion)
 }
 }*/
