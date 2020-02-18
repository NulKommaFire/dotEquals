//
//  SearchSheet.swift
//  dotEquals
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct SearchSheet: View {
    
    var unitData:[Unit]
    @Binding var searchResultID:Int
    @Binding var showSearchSheet:Bool
    @State var searchFor:String = ""
    var counter:Int = 0
    
    var body: some View {
        ZStack(alignment: .top) {
            BackgroundColor(color: Color.dotBackground)
            
            GeometryReader { geometry in
                VStack {
                    
                    HStack(alignment: .top, spacing: 0) {
                        
                        Image(systemName: "magnifyingglass")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 34, height: 20)
                            .foregroundColor(.dotBackgroundAccent)
                       
                        TextField("", text: self.$searchFor){
                            let searchResultUnits:[Unit] = self.unitData.filter{
                                self.searchFor.isEmpty ? true : $0.name.localizedStandardContains(self.searchFor)
                            }
                            if searchResultUnits.count > 1 {
                                self.searchResultID = searchResultUnits[0].id
                            }
                            self.showSearchSheet = false
                        }
                        .introspectTextField { textField in
                            textField.becomeFirstResponder()
                        }
                        .frame(minWidth: 0, maxWidth: .infinity, alignment: .bottomTrailing)
                        
                    }
                    .frame(height: 32)
                    .background(Color.dotBackgroundFocus)
                    .border(Color.dotBackgroundAccent, width: 1)
                    .padding(10)
                    
                    if self.searchFor != "" {
                        VStack(spacing: 0) {
                            ForEach(self.unitData.filter{
                                self.searchFor.isEmpty ? true : $0.name.localizedStandardContains(self.searchFor)
                            }, id: \.self) { name in
                                Button(action: {
                                    self.searchResultID = Int(name.id)
                                    self.showSearchSheet = false
                                }) {
                                    
                                    VStack(spacing: 0) {
                                        
                                        Divider()
                                        Text(name.name)
                                            .padding(10)
                                            //.frame(height: 28)
                                            .frame(minWidth:0, maxWidth: .infinity, alignment: .leading)
                                        //.border(Color.dotBackgroundAccent, width: 1)
                                        
                                    }
                                    .frame(height: 35)
                                    .frame(minWidth:0, maxWidth: .infinity, alignment: .leading)
                                    
                                }
                                .frame(minWidth:0, maxWidth: .infinity, alignment: .leading)
                                .listRowBackground(Color(UIColor.systemGray5))
                                .foregroundColor(Color.dotFont)
                                
                            }.frame(minWidth:0, maxWidth: .infinity)
                            
                            
                            
                        }
                        .frame(minWidth:0, maxWidth: .infinity, minHeight: 0, maxHeight: geometry.size.height * 0.8, alignment: .top)
                    }
                    
                    Divider()
                    Spacer()
                        .frame(minWidth:0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                    
                }
            }
        }
    }
}


/*struct SearchSheet_Previews: PreviewProvider {
 static var previews: some View {
 SearchSheet()
 }
 }*/
