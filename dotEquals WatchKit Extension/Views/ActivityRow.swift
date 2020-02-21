//
//  ActivityRow.swift
//  dotEquals WatchKit Extension
//
//  Created by Anders Munck on 20/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct ActivityRow: View {
    var activity:Category
    
    var body: some View {
        HStack {
            Image(activity.name)
            Spacer()
            Text(activity.name)
        }
    }
}

struct ActivityRow_Previews: PreviewProvider {
    static var previews: some View {
        let controller = WatchViewController()
        return ActivityRow(activity: controller.activityList[0])
    }
}
