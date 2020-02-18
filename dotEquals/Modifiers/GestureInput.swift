//
//  GestureInput.swift
//  dotEquals
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct GestureInput: ViewModifier {
    @Binding var inputValue:Double
    @Binding var inputValueDeltaX:Int
    @Binding var inputValueDeltaY:Int
    @State var oldOffsetHeight:Double = 0
    @State var oldOffsetWidth:Double = 0
    @State var valueIsChanging:Bool = false
    
    func body(content: Content) -> some View {
        content
            .gesture(DragGesture()
                .onChanged { value in
                    self.valueIsChanging = true
                    
                    // Calculate current accumulated offset
                    let currentOffsetHeight = Double(Int(-0.2 * Double(value.translation.height)))
                    let currentOffsetWidth = Double(Int(0.1 * Double(value.translation.width)))
                    
                    // Compare to previous accumulated offset
                    let offsetHeight = currentOffsetHeight - self.oldOffsetHeight
                    let offsetWidth = currentOffsetWidth - self.oldOffsetWidth
                    
                    // Check if offset is increasing or decreasing and update inputValue
                    let deltaY = self.positiveOrNegative(offsetHeight)
                    let deltaX = self.positiveOrNegative(offsetWidth)
                    self.inputValue += 1 * deltaY
                    self.inputValue += 0.1 * deltaX
                    
                    // Update state to drive animation
                    self.inputValueDeltaY = Int(deltaY)
                    self.inputValueDeltaX = Int(deltaX)
                    
                    // Remember offset for next cycle
                    self.oldOffsetHeight = currentOffsetHeight
                    self.oldOffsetWidth = currentOffsetWidth
                    
                }
            .onEnded { _ in
                self.valueIsChanging = false
                self.inputValueDeltaX = 0
                self.inputValueDeltaY = 0
            })
            .opacity(valueIsChanging ? 0.5 : 1) // Make content fade when changing value
        
        
    }
    
    // Check if number is positive or negative
    func positiveOrNegative(_ value:Double) -> Double {
        if value < 0 {
            return -1
        } else if value > 0 {
            return 1
        } else {
            return 0
        }
    }

    
}
