//
//  SearchImageListView.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/7/25.
//

import SwiftUI

struct SearchImageListView: View {
    let items: [SearchViewModel.SearchImageItem]
    let isLoading: Bool
    let onItemBookmarkTap: (SearchViewModel.SearchImageItem) -> Void
    let onReachBottom: () -> Void
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(items) { item in
                    SearchImageRowView(
                        item: item,
                        onBookmarkTap: {
                            onItemBookmarkTap(item)
                        }
                    )
                    .onAppear {
                        if item.id == items.last?.id {
                            onReachBottom()
                        }
                    }
                }
                
                if isLoading {
                    ProgressView()
                        .padding(.vertical, 16)
                }
            }
            .padding(.horizontal)
            .padding(.top, 12)
            .frame(maxWidth: .infinity)
            .frame(maxWidth: .infinity)
        }
    }
}

struct SearchImageListView_Previews: PreviewProvider {
    static var previews: some View {
        SearchImageListView(
            items: SearchMock.searchItems,
            isLoading: false,
            onItemBookmarkTap: { _ in },
            onReachBottom: { }
        )
        .previewDisplayName("SearchImageListView")
    }
}
