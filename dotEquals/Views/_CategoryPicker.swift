//
//  _CategoryPicker.swift
//  dotEquals
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct _CategoryPicker: View {

    @Binding var selectedCategoryIndex: Int
    var categoryList: [Category]
    var pickerID: Int

    var body: some View {
        Picker(selection: $selectedCategoryIndex, label: Text("Select Category")) {
            // Iterate over the elements, not a 0..<count range: the list changes
            // when the menu switches, and a stale range crashes the picker.
            ForEach(Array(categoryList.enumerated()), id: \.element.id) { index, category in
                HStack {
                    if category.type == "activity" {
                        Image(category.name)
                        Spacer()
                    }
                    Text(category.name).font(.title)
                }
                .tag(index)
            }
        }
        .labelsHidden()
        // Picker's default style changed to .menu in later iOS releases; the 2020
        // design relies on a wheel filling the top of the screen.
        .pickerStyle(.wheel)
        .frame(minWidth: 0, maxWidth: .infinity)
        .id(pickerID)
    }
}
