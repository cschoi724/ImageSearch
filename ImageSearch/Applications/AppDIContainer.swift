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
        
        let adapter: KakaoAPIKeyAdapter = KakaoAPIKeyAdapter(apiKey: "134b0f7735b0f676e80feccae1cceade")
        let networkClient: NetworkClient = AlamofireNetworkClient(adapter: adapter)
        let searchImageRemoteDataSource: SearchImageRemoteDataSource = DefaultSearchImageRemoteDataSource(
            client: networkClient
        )
        let searchImageRepository: SearchImageRepository = DefaultSearchImageRepository(
            remote: searchImageRemoteDataSource
        )
        
        let searchImageUseCase: SearchImagesUseCase = DefaultSearchImagesUseCase(
            repository: searchImageRepository
        )
        
        let viewModel = SearchViewModel(
            environment: .init(
                searchImagesUseCase: searchImageUseCase,
                loadBookmarksUseCase: PreviewLoadBookmarksUseCase(),
                toggleBookmarkUseCase: PreviewToggleBookmarkUseCase()
            )
        )
        
        return viewModel
    }
}

