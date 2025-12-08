//
//  SearchHeaderView.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/7/25.
//

import SwiftUI

struct SearchHeaderView: View {
    @Binding var query: String
    @Binding var selectedTab: SearchTab
    
    var body: some View {
        VStack(spacing: 8) {
            searchField
            tabPicker
        }
    }
    
    private var searchField: some View {
        HStack {
            Image(systemName: "magnifyingglass")
            TextField("검색어를 입력하세요", text: $query)
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
            
            if query.isEmpty == false {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(.secondarySystemBackground))
        )
    }
    
    private var tabPicker: some View {
        Picker("", selection: $selectedTab) {
            ForEach(SearchTab.allCases, id: \.self) { tab in
                Text(tab.rawValue)
                    .tag(tab)
            }
        }
        .pickerStyle(.segmented)
    }
}

struct SearchHeaderView_Previews: PreviewProvider {
    static var previews: some View {
        VStack {
            SearchHeaderView(
                query: .constant(""),
                selectedTab: .constant(.search)
            )
            .padding()
            
            SearchHeaderView(
                query: .constant("고양이"),
                selectedTab: .constant(.bookmark)
            )
            .padding()
        }
        .previewLayout(.sizeThatFits)
        .previewDisplayName("SearchHeaderView")
    }
}
