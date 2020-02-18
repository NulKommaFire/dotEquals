//
//  _CenterArrows.swift
//  dotEquals
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct Arrow: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let arrWidth:CGFloat = 0.6
        let arrHeadHeight:CGFloat = 0.45

        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY * arrHeadHeight))
        path.addLine(to: CGPoint(x: rect.maxX * (1-arrWidth)/2, y: rect.maxY * arrHeadHeight))
        path.addLine(to: CGPoint(x: rect.maxX * (1-arrWidth)/2, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX * (1+arrWidth)/2, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX * (1+arrWidth)/2, y: rect.maxY  * arrHeadHeight))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY * arrHeadHeight))

        return path
    }
}

struct _CenterArrows: View {
    var inputValueDeltaX:Int
    var inputValueDeltaY:Int
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                ZStack {
                    Arrow()
                        .fill(LinearGradient(gradient:  Gradient(colors: [Color.dotBackgroundAccent, Color.dotBackground]), startPoint: .top, endPoint: .bottom))
                        .frame(width: geometry.size.height * 0.2, height: geometry.size.height * 0.30)
                    
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(Color.dotBackground)
                        .offset(x: 0, y: geometry.size.height * -0.04)
                        .frame(width: geometry.size.height * 0.09, height: geometry.size.height * 0.025)
                    
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(Color.dotBackground)
                        .offset(x: 0, y: geometry.size.height * -0.04)
                        .frame(width: geometry.size.height * 0.025, height: geometry.size.height * 0.09)
                    
                    
                }
                Spacer()
                    .frame(width: geometry.size.height / 5, height: geometry.size.height * 0.3)
                ZStack {
                    Arrow()
                        .fill(LinearGradient(gradient:  Gradient(colors: [Color.dotBackgroundAccent, Color.dotBackground]), startPoint: .top, endPoint: .bottom))
                        .frame(width: geometry.size.height * 0.2, height: geometry.size.height * 0.30)
                        .rotationEffect(.degrees(180))
                    
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(Color.dotBackground)
                        .offset(x: 0, y: geometry.size.height * 0.04)
                        .frame(width: geometry.size.height * 0.09, height: geometry.size.height * 0.025)
                    
                }
                
                }
                .rotation3DEffect(.degrees(Double(self.inputValueDeltaY * -40)), axis: (x: 1, y: 0, z: 0))
                .rotation3DEffect(.degrees(Double(self.inputValueDeltaX * 20)), axis: (x: 0, y: 1, z: 1))
            .animation(.easeInOut)
        }
        
    }
}

struct dotArrows_Previews: PreviewProvider {
    static var previews: some View {
        _CenterArrows(inputValueDeltaX: 5, inputValueDeltaY: 0)
    }
}
