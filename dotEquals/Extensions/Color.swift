//
//  Color.swift
//  dotEquals
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

extension Color {
    static let dotFont = Color("dotFont")
    static let dotFontAccent = Color("dotFontAccent")
    static let dotBackground = Color("dotBackground")
    static let dotLogo = Color("dotLogo")
    static let dotLogoAlternate = Color("dotLogoAlternate")
    static let dotBackgroundFocus = Color("dotBackgroundFocus")
    static let dotBackgroundAccent = Color("dotBackgroundAccent")
    static let dotTransparent = Color("dotTransparent")

    /// The worlds are authored as hex, the way the design was drawn.
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}
