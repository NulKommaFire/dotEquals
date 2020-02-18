//
//  Menu.swift
//  dotEquals
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct MenuItem:Identifiable, Hashable {
    var id:Int
    var name:String
    var systemImage:String
    var color:Color
    var categoryFilter:String
}

struct Menu {
    static let items:[MenuItem] = [
        MenuItem(id: 1, name: "Convert", systemImage:"arrow.right.arrow.left", color: Color.dotLogo, categoryFilter: "dimension"),
        MenuItem(id: 2, name: "Activity", systemImage:"person.fill", color: Color.dotLogoAlternate, categoryFilter: "activity")
    ]
}
