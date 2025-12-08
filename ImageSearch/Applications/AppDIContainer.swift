//
//  AppDIContainer.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import Foundation

final class AppDIContainer {
    
    private let coreDataStack: CoreDataStack
    
    public init() {
        let coreDataStack = CoreDataStack(
            name: "ImageSearch",
            storeType: .persistent
        )
        self.coreDataStack = coreDataStack
    }
}

extension AppDIContainer {
    @MainActor
    func makeSearchViewModel() -> SearchViewModel {
        
        let adapter = KakaoAPIKeyAdapter(apiKey: "134b0f7735b0f676e80feccae1cceade")
        let networkClient = AlamofireNetworkClient(adapter: adapter)
        let searchImageRemoteDataSource = DefaultSearchImageRemoteDataSource(client: networkClient)
        let searchImageRepository = DefaultSearchImageRepository(remote: searchImageRemoteDataSource)
        let searchImageUseCase = DefaultSearchImagesUseCase(repository: searchImageRepository)
        
        let bookmarkLocalDataSource = CoreDataBookmarkLocalDataSource(coreDataStack: coreDataStack)
        let bookmarkRepository = DefaultBookmarkImageRepository(localDataSource: bookmarkLocalDataSource)
        let loadBookmarksUseCase = DefaultLoadBookmarksUseCase(repository: bookmarkRepository)
        let toggleBookmarkUseCase = DefaultToggleBookmarkUseCase(repository: bookmarkRepository)
        
        
        let viewModel = SearchViewModel(
            environment: .init(
                searchImagesUseCase: searchImageUseCase,
                loadBookmarksUseCase: loadBookmarksUseCase,
                toggleBookmarkUseCase: toggleBookmarkUseCase
            )
        )
        
        return viewModel
    }
}

