//
//  _unitPicker.swift
//  dotEquals
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct _unitPicker: View {
    @Binding var selectedUnitIndex: Int
    @Binding var showValue: Bool
    var unitList: [Unit]
    var pickerID: Int // Kept for call-site compatibility; the real identity is pickerStringId().
    var alignRight: Bool
    var width: CGFloat

    var body: some View {
        Picker(selection: $selectedUnitIndex, label: Text("Select Unit")) {
            ForEach(Array(unitList.enumerated()), id: \.element.id) { index, unit in
                HStack(spacing: 2) {
                    Text(unit.name)
                }
                .frame(width: width)
                .tag(index)
            }
        }
        .labelsHidden()
        .pickerStyle(.wheel)
        .id(pickerStringId())
        .frame(width: width)
        .gesture(
            DragGesture() // Hide the value overlay while the wheel is being dragged
                .onChanged { _ in showValue = false }
                .onEnded { _ in showValue = true }
        )
    }

    func pickerStringId() -> String {
        "Unit_\(selectedUnitIndex)_\(unitList.count)_\(unitList.first?.id ?? 0)_\(unitList.last?.id ?? 0)"
    }
}
