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
                items: itemsForSelectedTab,
                isLoading: viewModel.state.isLoading,
                onItemBookmarkTap: { item in
                    viewModel.send(.toggleBookmark(item))
                },
                onReachBottom: {
                    if selectedTab == .search {
                        viewModel.send(.loadNextPage)
                    }
                }
            )
            
            if let message = viewModel.state.errorMessage {
                ErrorMessageView(message: message)
            }
        }
    }
    
    private var itemsForSelectedTab: [SearchViewModel.SearchImageItem] {
        switch selectedTab {
        case .search:
            return viewModel.state.searchItems
        case .bookmark:
            return viewModel.state.bookmarkItems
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
