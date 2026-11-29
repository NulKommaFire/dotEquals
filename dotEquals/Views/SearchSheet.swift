//
//  SearchSheet.swift
//  dotEquals
//
//  Created by Anders Munck on 18/02/2020.
//  Copyright © 2020 Anders Munck. All rights reserved.
//

import SwiftUI

struct SearchSheet: View {

    var unitData: [Unit]
    @Binding var searchResultID: Int
    @Binding var showSearchSheet: Bool

    @State private var searchFor: String = ""
    @FocusState private var isFocused: Bool

    private var matches: [Unit] {
        searchFor.isEmpty
            ? []
            : unitData.filter { $0.name.localizedStandardContains(searchFor) }
    }

    var body: some View {
        ZStack(alignment: .top) {
            BackgroundColor(color: Color.dotBackground)

            GeometryReader { geometry in
                VStack {
                    HStack(alignment: .center, spacing: 0) {
                        Image(systemName: "magnifyingglass")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 34, height: 20)
                            .foregroundColor(.dotBackgroundAccent)

                        TextField("", text: $searchFor)
                            .focused($isFocused)
                            .onSubmit { commitFirstMatch() }
                            .frame(minWidth: 0, maxWidth: .infinity)
                    }
                    .frame(height: 32)
                    .background(Color.dotBackgroundFocus)
                    .border(Color.dotBackgroundAccent, width: 1)
                    .padding(10)

                    if !matches.isEmpty {
                        ScrollView {
                            VStack(spacing: 0) {
                                ForEach(matches) { unit in
                                    Button {
                                        searchResultID = unit.id
                                        showSearchSheet = false
                                    } label: {
                                        VStack(spacing: 0) {
                                            Divider()
                                            Text(unit.name)
                                                .padding(10)
                                                .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
                                        }
                                        .frame(height: 35)
                                        .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
                                    }
                                    .foregroundColor(Color.dotFont)
                                }
                            }
                        }
                        .frame(minWidth: 0, maxWidth: .infinity,
                               minHeight: 0, maxHeight: geometry.size.height * 0.8,
                               alignment: .top)
                    }

                    Divider()
                    Spacer()
                        .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                }
            }
        }
        .onAppear { isFocused = true }
    }

    private func commitFirstMatch() {
        if let first = matches.first {
            searchResultID = first.id
        }
        showSearchSheet = false
    }
}
