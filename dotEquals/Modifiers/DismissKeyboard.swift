//
//  DismissKeyboard.swift
//  dotEquals
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

/// Taps anywhere outside the input field put the value display back.
/// Hiding the text field removes it from the hierarchy, which gives up focus
/// and dismisses the keyboard — no UIApplication window walking needed.
struct DismissKeyboard: ViewModifier {
    @Binding var showTextfield: Bool

    func body(content: Content) -> some View {
        content
            .onTapGesture { showTextfield = false }
    }
}
