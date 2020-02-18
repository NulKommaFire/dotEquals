//
//  MenuButton.swift
//  dotEquals
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct MenuButton: View {
    
    //@EnvironmentObject var settings: UserSettings
    @Binding var selectedMenu:MenuItem
    var buttonValue:Int
    var menu = Menu.items
    
    var body: some View {
        Button(action: {
            self.selectedMenu = self.menu[self.buttonValue]
        }) {
            VStack(spacing:3) {
                Image(systemName: self.menu[self.buttonValue].systemImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(height: 28)
                Text(self.menu[self.buttonValue].name).font(.footnote)
            }
            .frame(height: 35)
        .padding()
            .frame(minWidth:0, maxWidth: .infinity, alignment: .center)
            .foregroundColor( self.menu[self.buttonValue].id == self.selectedMenu.id ? self.menu[self.buttonValue].color : Color.dotBackgroundAccent)
        }
    }
}

