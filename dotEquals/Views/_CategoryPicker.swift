//
//  _CategoryPicker.swift
//  dotEquals
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct _CategoryPicker: View {
    
    @Binding var selectedCategoryIndex:Int
    var categoryList:[Category]
    var pickerID:Int
    
    var body: some View {
        
            Picker(selection: self.$selectedCategoryIndex, label: Text("Select Category")) {
                ForEach(0 ..< self.categoryList.count, id: \.self) {
                 Text(self.categoryList[$0].name)
                 .font(.title)
                 }
                
            }
            .labelsHidden()
            .frame(minWidth: 0, maxWidth: .infinity)
            .id(self.pickerID)
        
    }
}

/*struct CategoryPicker_Previews: PreviewProvider {
    static var previews: some View {
        CategoryPicker()
    }
}*/
