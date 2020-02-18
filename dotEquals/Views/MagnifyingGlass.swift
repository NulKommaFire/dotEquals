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
    
    var body: some View {
        GeometryReader { geometry in
            Button(action: {
                self.showSearchSheet.toggle()
            }) {
                Image(systemName: "magnifyingglass")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: geometry.size.height)
                .foregroundColor(.dotBackgroundAccent)
            }
            
            
        }
        
    }
}

/*struct Search_Previews: PreviewProvider {
    static var previews: some View {
        MagnifyingGlass()
    }
}*/
