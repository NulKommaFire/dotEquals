//
//  __InputTextfield.swift
//  dotEquals
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct __InputTextfield: View {

    @Binding var showTextfield: Bool
    @Binding var inputValueString: String

    // Replaces the old UIKit introspection that reached into SwiftUI's private
    // view hierarchy to call becomeFirstResponder().
    @FocusState private var isFocused: Bool

    var body: some View {
        TextField("", text: $inputValueString)
            .focused($isFocused)
            .onSubmit { showTextfield = false }
            .frame(height: 32)
            .frame(minWidth: 0, maxWidth: .infinity)
            .keyboardType(.decimalPad)
            .onAppear { isFocused = true }
    }
}
