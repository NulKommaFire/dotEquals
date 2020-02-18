//
//  ConversionView.swift
//  dotEquals
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct ConversionView: View {
    
    // Home input
    @ObservedObject var conversion:ConversionFactory
    var selectedMenu:MenuItem
    
    // State input
    @State var showSearchSheet = false
    @State var inputValueDeltaX:Int = 0
    @State var inputValueDeltaY:Int = 0
    @State var showPopover:Bool = false
    
    var body: some View {
        ZStack {
            BackgroundColor(color: Color.dotBackground)
            
            // Main content
            GeometryReader { geometry in
                VStack(spacing: 0) {

                        _CategoryPicker(
                        selectedCategoryIndex: self.$conversion.selectedCategoryIndex,
                        categoryList: self.conversion.categories,
                        pickerID: self.selectedMenu.id )
                        .frame(height: geometry.size.height * 0.30 )
                           // .animation(Animation.easeInOut(duration: 0.5))
                    
                    ZStack {
                        HStack(spacing: 0) {
                            ZStack {
                                _unitPicker(
                                    selectedUnitIndex: self.$conversion.selectedInputUnitIndex,
                                    showValue: self.$conversion.showInputValue,
                                    unitList: self.conversion.inputUnits,
                                    pickerID: self.conversion.selectedInputUnitIndex)
                                    
                                    
                                _UnitValue(
                                    showPopover: self.$showPopover,
                                    showTextfield: self.$conversion.showInputTextfield,
                                    inputValueString: self.$conversion.inputValueString,
                                    inputValueText: self.conversion.formatInputValue(self.conversion.inputValue),
                                    selectedUnit: self.conversion.selectedInputUnit,
                                    acceptInput: true)
                                    .opacity(self.conversion.showInputValue ? 0.8 : 0.0 )
                                    
                                
                            }.frame(width: geometry.size.width * 0.45)
                            
                            Spacer().frame(width: geometry.size.width * 0.10)
                            
                            ZStack {
                                _unitPicker(
                                    selectedUnitIndex: self.$conversion.selectedOutputUnitIndex,
                                    showValue: self.$conversion.showOutputValue,
                                    unitList: self.conversion.outputUnits,
                                    pickerID: self.conversion.selectedInputUnitIndex)
                                
                                _UnitValue(
                                    showPopover: self.$showPopover,
                                    showTextfield: self.$conversion.showOutputTextfield,
                                    inputValueString: self.$conversion.outputValueString,
                                    inputValueText: self.conversion.formatOutputValue(self.conversion.convertUnit(self.conversion.inputValue, inputUnit: self.conversion.selectedInputUnit, outputUnit: self.conversion.selectedOutputUnit), viewWidth: Int(geometry.size.width), viewHeight: Int(geometry.size.height)),
                                    selectedUnit: self.conversion.selectedOutputUnit,
                                    acceptInput: false)
                                    .opacity(self.conversion.showOutputValue ? 0.8 : 0.0 )
                                
                                /*if self.showPopover {
                                    Text(String(self.conversion.convertUnit(self.conversion.inputValue, conversionUnit: self.conversion.selectedOutputUnit)))
                                        .background(Color.dotBackgroundAccent)
                                        .opacity(0.9)
                                        .foregroundColor(Color.dotFont)
                                        .offset(x: 0, y: -25)
                                        .onAppear {
                                            let delay = BlockOperation { Thread.sleep(forTimeInterval: 2) }
                                            let removePopover = BlockOperation { self.showPopover = false }
                                            removePopover.addDependency(delay)
                                            delay.start()
                                            removePopover.start()
                                        }
                                }*/
                                
                            }
                            .frame(width: geometry.size.width * 0.45)
                            .clipped()
                        }
                        
                        _CenterArrows(
                            inputValueDeltaX: self.inputValueDeltaX,
                            inputValueDeltaY: self.inputValueDeltaY
                        )
                            .frame(height: geometry.size.height * 0.22 )
                        
                        _CenterDot(
                            inputValue: self.$conversion.inputValue,
                            inputValueDeltaX: self.$inputValueDeltaX,
                            inputValueDeltaY: self.$inputValueDeltaY,
                            logoColor: self.selectedMenu.color)
                            .frame(width: geometry.size.width * 0.10 + 20)
                        
                        
                        
                    }.frame(height: geometry.size.height * 0.40)
                     
                        VStack(spacing: 0) {
                            
                            if self.conversion.selectedMenu.id == 1 {
                            
                                MagnifyingGlass(
                                    showSearchSheet: self.$showSearchSheet)
                                    .frame(height: geometry.size.height * 0.1)
                                    .sheet(isPresented: self.$showSearchSheet) {
                                
                                SearchSheet(
                                    unitData: self.conversion.unitData,
                                    searchResultID: self.$conversion.searchResultID,
                                    showSearchSheet: self.$showSearchSheet)
                                    }
                                
                            } else {
                                Image(self.conversion.selectedCategory.name)
                                    .resizable()
                                    .scaledToFit()
                                    .foregroundColor(Color.dotBackgroundAccent)
                                    .frame(height: geometry.size.height * 0.25)
                                    .opacity(0.5)
                                }
                        
                        }.frame(height: geometry.size.height * 0.30) // Fill in bottom third of screen
                        
                
                }.frame(height: geometry.size.height)
            }
        }.modifier(DismissKeyboard(showTextfield: self.$conversion.showInputTextfield)) // Dismiss keyboard from InputValueTextField when clicking anywhere on screen
    }
}

/*struct ConversionView_Previews: PreviewProvider {
    
    static var previews: some View {
        ConversionView(selectedMenu: )
    }
}*/
