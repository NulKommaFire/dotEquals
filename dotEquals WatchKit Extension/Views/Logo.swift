//
//  Logo.swift
//  dotEquals
//
//  Created by Anders Munck on 20/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct Logo: View {
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(Color.dotLogo)
                        .frame(width: geometry.size.width, height: geometry.size.width)
                        //.animation(Animation.easeInOut(duration: 0.5))
                    VStack(spacing: geometry.size.width/18) {
                        RoundedRectangle(cornerRadius: geometry.size.width/50, style: .continuous)
                            .fill(Color.white)
                            .frame(width: geometry.size.width/1.8, height: geometry.size.width/7)
                        RoundedRectangle(cornerRadius: geometry.size.width/50, style: .continuous)
                            .fill(Color.white)
                            .frame(width: geometry.size.width/1.8, height: geometry.size.width/7)
                    }
                }
            }
        }
    }
}

struct dotLogo_Previews: PreviewProvider {
    static var previews: some View {
        Logo()
    }
}
