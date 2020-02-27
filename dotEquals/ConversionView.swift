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
    @ObservedObject var controller:IOSViewController
    var selectedMenu:MenuItem
    
    // State input
    @State var showSearchSheet = false
    @State var inputValueDeltaX:Int = 0
    @State var inputValueDeltaY:Int = 0
    @State var showPopover:Bool = false
    
    // Height alignment: Total should be = 1
    let topSectionHeight:CGFloat = 0.4
    let midSectionHeight:CGFloat = 0.3
    let botSectionHeight:CGFloat = 0.3
    
    var body: some View {
        ZStack {
            BackgroundColor(color: Color.dotBackground)
            
            // Main content
            GeometryReader { geometry in
                VStack(spacing: 0) {
                    
                        _CategoryPicker(
                        selectedCategoryIndex: self.$controller.selectedCategoryIndex,
                        categoryList: self.controller.categories,
                        pickerID: self.selectedMenu.id )
                            .frame(width: geometry.size.width, height: geometry.size.height * self.topSectionHeight )
                    
                    ZStack {
                        HStack(spacing: 0) {
                            ZStack {
                                _unitPicker(
                                    selectedUnitIndex: self.$controller.selectedInputUnitIndex,
                                    showValue: self.$controller.showInputValue,
                                    unitList: self.controller.inputUnits,
                                    pickerID: self.controller.selectedInputUnitIndex,
                                    alignRight: false,
                                    width: geometry.size.width * 0.45)
                                    
                                    
                                _UnitValue(
                                    showPopover: self.$showPopover,
                                    showTextfield: self.$controller.showInputTextfield,
                                    inputValueString: self.$controller.inputValueString,
                                    inputValueText: self.controller.formatInputValue(self.controller.inputValue),
                                    selectedUnit: self.controller.selectedInputUnit,
                                    acceptInput: true)
                                    .opacity(self.controller.showInputValue ? 1.0 : 0.0 )
                                    .frame(width: geometry.size.width * 0.45)
                                    
                                
                                }.frame(width: geometry.size.width * 0.45)
                            
                            Spacer().frame(width: geometry.size.width * 0.1)
                            
                            ZStack {
                                _unitPicker(
                                    selectedUnitIndex: self.$controller.selectedOutputUnitIndex,
                                    showValue: self.$controller.showOutputValue,
                                    unitList: self.controller.outputUnits,
                                    pickerID: self.controller.selectedInputUnitIndex,
                                    alignRight: true,
                                    width: geometry.size.width * 0.45)
                                
                                _UnitValue(
                                    showPopover: self.$showPopover,
                                    showTextfield: self.$controller.showOutputTextfield,
                                    inputValueString: self.$controller.outputValueString,
                                    inputValueText: self.controller.formatOutputValue(convertUnit(self.controller.inputValue, inputUnit: self.controller.selectedInputUnit, outputUnit: self.controller.selectedOutputUnit), viewWidth: Int(geometry.size.width), viewHeight: Int(geometry.size.height)),
                                    selectedUnit: self.controller.selectedOutputUnit,
                                    acceptInput: false)
                                    .opacity(self.controller.showOutputValue ? 1.0 : 0.0 )
                                    .frame(width: geometry.size.width * 0.45)
                                
                                /*if self.showPopover {
                                    Text(String(self.controller.convertUnit(self.controller.inputValue, conversionUnit: self.controller.selectedOutputUnit)))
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
                                
                                }.frame(width: geometry.size.width * 0.45)
                            //.clipped()
                        }.frame(width: geometry.size.width)
                        
                        _CenterArrows(
                            inputValueDeltaX: self.inputValueDeltaX,
                            inputValueDeltaY: self.inputValueDeltaY
                        )
                            .frame(minHeight: geometry.size.width * 0.10 + 50, maxHeight: geometry.size.width * 0.10 + 150)
                        
                        _CenterDot(
                            inputValue: self.$controller.inputValue,
                            inputValueDeltaX: self.$inputValueDeltaX,
                            inputValueDeltaY: self.$inputValueDeltaY,
                            showTextfield: self.$controller.showInputTextfield,
                            logoColor: self.selectedMenu.color)
                            .frame(width: geometry.size.width * 0.10 + 10)
                        
                        
                        
                    }.frame(width: geometry.size.width, height: geometry.size.height * self.midSectionHeight)
                     
                    HStack(alignment: .center) {
                            
                            if self.controller.selectedMenu.id == 1 {
                            
                                MagnifyingGlass(
                                    showSearchSheet: self.$showSearchSheet,
                                    selectedUnitText: self.controller.selectedInputUnit.description)
                                    .frame(height: geometry.size.height * 0.1)
                                    .sheet(isPresented: self.$showSearchSheet) {
                                
                                    SearchSheet(
                                        unitData: self.controller.unitData,
                                        searchResultID: self.$controller.searchResultID,
                                        showSearchSheet: self.$showSearchSheet)
                                        }
                                
                            } else {
                                /*Image(self.controller.selectedCategory.name)
                                    .resizable()
                                    .scaledToFit()
                                    .foregroundColor(Color.dotBackgroundAccent)
                                    .frame(height: geometry.size.height * 0.25)
                                    .opacity(0.5)*/
                                }
                        
                        }.frame(height: geometry.size.height * self.botSectionHeight)
                        
                
                }.frame(minHeight: 0, maxHeight: .infinity)
            }
        }.modifier(DismissKeyboard(showTextfield: self.$controller.showInputTextfield)) // Dismiss keyboard from InputValueTextField when clicking anywhere on screen
    }
}

/*struct ConversionView_Previews: PreviewProvider {
    
    static var previews: some View {
        ConversionView(selectedMenu: )
    }
}*/
