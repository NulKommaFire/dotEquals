//
//  Home.swift
//  dotEquals
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct Home: View {
    //@EnvironmentObject var settings: UserSettings
    @ObservedObject var controller = IOSViewController()
    
    var body: some View {
        ZStack {
            BackgroundColor(color: Color.dotBackground)
            
            GeometryReader { geometry in
                VStack(alignment: .center, spacing: 0) {
                    
                        ConversionView(
                            controller: self.controller,
                            selectedMenu: self.controller.selectedMenu)
                        .frame(minWidth:0, maxWidth:.infinity, minHeight:0, maxHeight:.infinity, alignment:.top)
                   
                    HStack(spacing:0) {
                        
                        MenuButton(
                            selectedMenu: self.$controller.selectedMenu,
                            buttonValue: 0)
                        MenuButton(
                            selectedMenu: self.$controller.selectedMenu,
                            buttonValue: 1)
                        
                    }//.frame(minWidth:0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity, alignment: .center)
                        .frame(minHeight: 50, maxHeight: 60)
                }.frame(minWidth:0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity, alignment: .center)
            }
        }
        
    }
}

struct Home_Previews: PreviewProvider {
    static var previews: some View {
        Home()
    }
}
