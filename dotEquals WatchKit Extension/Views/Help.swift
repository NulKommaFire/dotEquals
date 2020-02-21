//
//  Help.swift
//  dotEquals WatchKit Extension
//
//  Created by Anders Munck on 21/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct Help: View {
    var body: some View {
        ZStack {
            
            Logo().opacity(0.1)
            
            VStack(alignment: .leading) {
                HStack(alignment: .top) {
                    Text("1.")
                    Text("Select activity")
                }
                HStack(alignment: .top) {
                    Text("2.")
                    Text("Select unit")
                }
                HStack(alignment: .top) {
                    Text("3.")
                    Text("Use crown to change value")
                }
                
            }
        }
        
        
    }
}

struct Help_Previews: PreviewProvider {
    static var previews: some View {
        Help()
    }
}
