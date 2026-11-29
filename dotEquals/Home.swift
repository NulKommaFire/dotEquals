//
//  Home.swift
//  dotEquals
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct Home: View {

    @State private var model = AppModel()

    var body: some View {
        ConverterScreen(model: model)
            .onAppear {
                #if DEBUG
                ConversionChecks.run()
                #endif
            }
    }
}

#Preview {
    Home()
}
