//
//  MagnifyingGlass.swift
//  dotEquals
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct MagnifyingGlass: View {
    
    @Binding var showSearchSheet:Bool
    var selectedUnitText:String
    @State var textMaxWidth:CGFloat = 600
    
    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { geometry in
                
                Button(action: {
                    self.showSearchSheet.toggle()
                }) {
                    ZStack {
                        
                        Image(systemName: "magnifyingglass")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(height: geometry.size.height)
                            .foregroundColor(.dotBackgroundAccent)
                        
                        if self.selectedUnitText != "" {
                            VStack(alignment: .center, spacing: 0) {
                                Text("Did you know")
                                    .font(.headline)
                                    .foregroundColor(Color.dotFontAccent)
                                    .frame(height: 20)
                                Text("\(self.selectedUnitText)")
                                    .font(.footnote)
                                    .lineLimit(5)
                                    .multilineTextAlignment(.center)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .frame(maxWidth: geometry.size.width * 0.9)
                                    .foregroundColor(Color.dotFontAccent)
                            }
                            .frame(minWidth:0, maxWidth: .infinity, minHeight:0, maxHeight: .infinity)
                            .animation(.easeInOut(duration: 2.0), value: self.selectedUnitText)
                        }
                    }
                }
            }
        }.frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity, alignment: .center)
    }
}

/*struct Search_Previews: PreviewProvider {
 static var previews: some View {
 MagnifyingGlass()
 }
 }*/
