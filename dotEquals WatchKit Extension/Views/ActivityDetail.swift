//
//  ActivityDetail.swift
//  dotEquals WatchKit Extension
//
//  Created by Anders Munck on 20/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct ActivityDetail: View {
    @ObservedObject var controller: WatchViewController
    var activity: Category
    
    var activityIndex: Int {
        controller.activityList.firstIndex(where: { $0.id == activity.id })!
    }
    
    var activityDimensions: [String] {
        controller.createSelectedActivityDimensions(activity: activity)
    }
    
    @State var inputValue = 0.0
    @State var inputValues: [CGFloat] = []
    
    var body: some View {
        ZStack {
            HStack {
                Image(activity.name)
                .resizable()
                    .foregroundColor(Color.dotBackgroundAccent)
                    .opacity(0.1)
            }
            
            ScrollView {
                ForEach(activityDimensions, id: \.self) { dimension in
                    
                    Section(header: Text(dimension)) {
                        
                        ForEach(self.controller.createSelectedActivityDimensionUnits(activity: self.activity.name, dimension: dimension), id: \.self) { unit in
                            
                            UnitRow(unit: unit, selectedUnit: self.$controller.selectedActivityDimensionUnit, inputValue: self.inputValue)
                                .foregroundColor(self.controller.selectedActivityDimensionUnit.id == unit.id ? Color.dotLogo : .gray)
                                .frame(height: 30)
                            .focusable(true)
                                .digitalCrownRotation(self.$inputValue, from: unit.inputMinimum, through: 100, by: unit.inputStep, sensitivity: .low)
                                    
                            
                           
                        }
                    }
                    
                    
                }
            }
        }
    }
}

struct ActivityDetail_Previews: PreviewProvider {
    static var previews: some View {
        let controller = WatchViewController()
        return ActivityDetail(controller: controller, activity: controller.activityList[1])
    }
}

