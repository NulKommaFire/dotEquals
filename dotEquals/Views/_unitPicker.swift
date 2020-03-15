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
    var alignRight:Bool
    var width:CGFloat
    
    var body: some View {
        
        Picker(selection: self.$selectedUnitIndex, label: Text("Select Unit")) {
            ForEach(0 ..< self.unitList.count, id: \.self) { index in
                HStack(spacing: 2) {
                    //if !self.alignRight { Spacer() }
                    Text("\(self.unitList[index].name)")
                    //if self.alignRight { Spacer() }
                }.frame(width:self.width)
            }
        }
        .labelsHidden()
        .pickerStyle(WheelPickerStyle())
        .id(self.pickerStringId())
        .frame(width: self.width)
        .gesture(
            DragGesture() // Show or hide the input text field and remove the keyboard if it is enabled
                .onEnded { _ in
                    self.showValue = true
            }
            .onChanged { _ in
                self.showValue = false
            }
        )
    }
    
    func pickerStringId() -> String {
        return "Unit_\(self.selectedUnitIndex)_\(self.unitList.count)_\(self.unitList.first?.id ?? 0)_\(self.unitList.last?.id ?? 0)"
    }
}

/*struct InputPicker_Previews: PreviewProvider {
 static var previews: some View {
 InputPicker(conversion: $Conversion)
 }
 }*/
