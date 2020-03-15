//
//  BackgroundColor.swift
//  dotEquals
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct BackgroundColor: View {
    var color:Color
    
    
    var body: some View {
        Rectangle()
        //.fill(LinearGradient(gradient: Gradient(colors: [.dotBackground, .dotBackgroundAccent, .dotBackground]), startPoint: .top, endPoint: .bottom))
        .fill(color)
        .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
        .edgesIgnoringSafeArea(.all)
    }
}

struct BackgroundColor_Previews: PreviewProvider {
    static var previews: some View {
        BackgroundColor(color: Color.dotBackground)
    }
}
