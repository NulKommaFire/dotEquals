//
//  UnitRow.swift
//  dotEquals WatchKit Extension
//
//  Created by Anders Munck on 20/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct UnitRow: View {
    var unit:Unit
    @Binding var selectedUnit:Unit
    var inputValue:Double
    
    var body: some View {
        Button(action: {
            self.selectedUnit = self.unit
        }) {
            HStack {
                Text("\(unit.name)")
                Spacer()
                if unit.dimension == selectedUnit.dimension {
                    
                    Text("\(convertUnit(inputValue, inputUnit: selectedUnit, outputUnit: unit), specifier: "%.2f")")
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

/*struct UnitRow_Previews: PreviewProvider {
    
    static var previews: some View {
        let controller = WatchViewController()
        return Group {
            UnitRow(unit: Units.units[52], selectedUnit: controller.$selectedActivityDimensionUnit, inputValue: 1)
            UnitRow(unit: Units.units[50], selectedUnit: Units.units[50], inputValue: 1)
        }
        
    }
}*/

/*
 struct LandmarkRow: View {
     var landmark: Landmark

     var body: some View {
         HStack {
             landmark.image
                 .resizable()
                 .frame(width: 50, height: 50)
             Text(landmark.name)
             Spacer()

             if landmark.isFavorite {
                 Image(systemName: "star.fill")
                     .imageScale(.medium)
                     .foregroundColor(.yellow)
             }
         }
     }
 }

 struct LandmarkRow_Previews: PreviewProvider {
     static var previews: some View {
         Group {
             LandmarkRow(landmark: landmarkData[0])
             LandmarkRow(landmark: landmarkData[1])
         }
         .previewLayout(.fixed(width: 300, height: 70))
     }
 }

 */
