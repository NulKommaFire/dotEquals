//
//  _CenterDot.swift
//  dotEquals
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct _CenterDot: View {
    @Binding var inputValue:Double
    @Binding var inputValueDeltaX:Int
    @Binding var inputValueDeltaY:Int
    @Binding var showTextfield:Bool
    var logoColor:Color
    
    var body: some View {
            GeometryReader { geometry in
                
                VStack(spacing: 0) {
                    ZStack {
                        Circle()
                            .fill(self.logoColor)
                            .frame(width: geometry.size.width, height: geometry.size.width)
                            //.animation(Animation.easeInOut(duration: 0.5))
                        VStack(spacing: geometry.size.width/18) {
                            RoundedRectangle(cornerRadius: geometry.size.width/50, style: .continuous)
                                .fill(Color.white)
                                .frame(width: geometry.size.width/1.8, height: geometry.size.width/7)
                            RoundedRectangle(cornerRadius: geometry.size.width/50, style: .continuous)
                                .fill(Color.white)
                                .frame(width: geometry.size.width/1.8, height: geometry.size.width/7)
                        }
                    }
                }
                .modifier(
                    GestureInput(
                        inputValue: self.$inputValue,
                        inputValueDeltaX: self.$inputValueDeltaX,
                        inputValueDeltaY: self.$inputValueDeltaY,
                        showTextfield: self.$showTextfield))
                }
            
    }
}



/*struct dotEqualsLogo_Previews: PreviewProvider {
    
    @ObservedObject var controller = Conversion()
    
    static var previews: some View {
        _CenterDot(inputValue: conversion.inputValue)
    }
}*/
