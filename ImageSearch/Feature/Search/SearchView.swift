//
//  SearchView.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/7/25.
//

import SwiftUI

enum SearchTab: String, CaseIterable {
    case search = "검색"
    case bookmark = "북마크"
}

struct SearchView: View {
    
    @StateObject private var viewModel: SearchViewModel
    @State private var selectedTab: SearchTab = .search

    init(viewModel: SearchViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                SearchHeaderView(
                    query: Binding(
                        get: { viewModel.state.query },
                        set: { viewModel.send(.queryChanged($0)) }
                    ),
                    selectedTab: $selectedTab
                )
                .padding(.horizontal)
                .padding(.top, 12)
                .padding(.bottom, 8)
                
                Divider()
                
                content
            }
            .navigationTitle("이미지 검색")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                viewModel.send(.onAppear)
            }
        }
    }
    
    @ViewBuilder
    private var content: some View {
        ZStack {
            SearchImageListView(
                items: viewModel.state.searchItems,
                isLoading: viewModel.state.isLoading && selectedTab == .search,
                onItemBookmarkTap: { item in
                    viewModel.send(.toggleBookmark(item))
                },
                onReachBottom: {
                    if selectedTab == .search {
                        viewModel.send(.loadNextPage)
                    }
                }
            )
            .opacity(selectedTab == .search ? 1 : 0)
            .allowsHitTesting(selectedTab == .search)

            BookmarkListView(
                items: viewModel.state.bookmarkItems,
                onItemBookmarkTap: { item in
                    viewModel.send(.toggleBookmark(item))
                }
            )
            .opacity(selectedTab == .bookmark ? 1 : 0)
            .allowsHitTesting(selectedTab == .bookmark)

            if let message = viewModel.state.errorMessage {
                ErrorMessageView(message: message)
            }
        }
    }
}

struct SearchView_Previews: PreviewProvider {
    static var previews: some View {
        SearchView(
            viewModel: SearchViewModel(
                environment: SearchMock.environment()
            )
        )
    }
}
