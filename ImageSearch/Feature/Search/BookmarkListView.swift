//
//  BookmarkListView.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import SwiftUI

struct BookmarkListView: View {
    let items: [SearchViewModel.SearchImageItem]
    let onItemBookmarkTap: (SearchViewModel.SearchImageItem) -> Void
    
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
                }
            }
            .padding(.horizontal)
            .padding(.top, 12)
            .frame(maxWidth: .infinity)
            .frame(maxWidth: .infinity)
        }
    }
}

struct BookmarkListViewPreviews: PreviewProvider {
    static var previews: some View {
        BookmarkListView(
            items: SearchMock.bookmarkItems,
            onItemBookmarkTap: { _ in }
        )
        .previewDisplayName("BookmarkListView")
    }
}
