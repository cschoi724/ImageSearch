//
//  AppDIContainer.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import Foundation

final class AppDIContainer {
    
    public init() {
    }
}


extension AppDIContainer {
    @MainActor
    func makeSearchViewModel() -> SearchViewModel {
        
        let viewModel = SearchViewModel(
            environment: .init(
                searchImagesUseCase: PreviewSearchImagesUseCase(),
                loadBookmarksUseCase: PreviewLoadBookmarksUseCase(),
                toggleBookmarkUseCase: PreviewToggleBookmarkUseCase()
            )
        )
        
        return viewModel
    }
}

