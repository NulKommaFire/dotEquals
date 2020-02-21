//
//  ContentView.swift
//  dotEquals WatchKit Extension
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct ContentView: View {
    @ObservedObject var controller = WatchViewController()
    var categoryList = Categories.categories.filter { $0.type == "activity" }
    
    
    var body: some View {
        VStack {
            //Logo().frame(width: 15, height: 10)
            List {
                
                ForEach(controller.activityList) { activity in
                    NavigationLink(destination: ActivityDetail(controller: self.controller, activity: activity)) {
                        ActivityRow(activity: activity)
                            //.onTapGesture { self.controller.selectedActivity = activity }
                    }
                    
                }
                
                NavigationLink(destination: Help()) {
                    HStack {
                        Text("Help")
                    }.frame(minWidth: 0, maxWidth: .infinity)
                }
            }
        }
        
    }
    
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
