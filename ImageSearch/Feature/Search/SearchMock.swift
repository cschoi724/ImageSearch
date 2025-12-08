//
//  SearchMock.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import SwiftUI

enum SearchMock {
    static let image1 = ImageItem(
        id: "1",
        collection: "blog",
        thumbnailUrl: "https://picsum.photos/400/300",
        imageUrl: "https://picsum.photos/800/600",
        width: 800,
        height: 600,
        displaySiteName: "site1",
        docUrl: nil,
        datetime: nil
    )
    
    static let image2 = ImageItem(
        id: "2",
        collection: "cafe",
        thumbnailUrl: "https://picsum.photos/400/320",
        imageUrl: "https://picsum.photos/1200/800",
        width: 1200,
        height: 800,
        displaySiteName: "site2",
        docUrl: nil,
        datetime: nil
    )
    
    static let image3 = ImageItem(
        id: "3",
        collection: "etc",
        thumbnailUrl: "https://picsum.photos/400/260",
        imageUrl: "https://picsum.photos/900/900",
        width: 900,
        height: 900,
        displaySiteName: "site3",
        docUrl: nil,
        datetime: nil
    )
    
    static var images: [ImageItem] {
        [image1, image2, image3]
    }
    
    static func imagesForRequest(_ request: SearchImagesRequest) -> [ImageItem] {
        let page = max(request.page, 1)
        let size = max(request.size, 1)
        let startIndex = (page - 1) * size
        let endIndex = startIndex + size
        
        return (startIndex..<endIndex).map { index in
            let i = index + 1
            let width: Int = 900
            let height: Int = 900
            
            return ImageItem(
                id: "\(i)",
                collection: "collection\(i % 3)",
                thumbnailUrl: "https://picsum.photos/seed/preview-\(i)/400/300",
                imageUrl: "https://picsum.photos/seed/preview-\(i)/\(width)/\(height)",
                width: width,
                height: height,
                displaySiteName: "site\(i % 5)",
                docUrl: nil,
                datetime: nil
            )
        }
    }
    
    static let searchItems: [SearchViewModel.SearchImageItem] = [
        SearchViewModel.SearchImageItem(image: image1, isBookmarked: false),
        SearchViewModel.SearchImageItem(image: image2, isBookmarked: true),
        SearchViewModel.SearchImageItem(image: image3, isBookmarked: false)
    ]
    
    static let bookmarkItems: [SearchViewModel.SearchImageItem] = [
        SearchViewModel.SearchImageItem(image: image1, isBookmarked: true),
        SearchViewModel.SearchImageItem(image: image2, isBookmarked: true),
        SearchViewModel.SearchImageItem(image: image3, isBookmarked: true)
    ]
    
    static func environment() -> SearchViewModel.Environment {
        SearchViewModel.Environment(
            searchImagesUseCase: PreviewSearchImagesUseCase(),
            loadBookmarksUseCase: PreviewLoadBookmarksUseCase(),
            toggleBookmarkUseCase: PreviewToggleBookmarkUseCase()
        )
    }
}

struct PreviewSearchImagesUseCase: SearchImagesUseCase {
    func callAsFunction(_ request: SearchImagesRequest) async throws -> SearchImagesResult {
        let items = SearchMock.imagesForRequest(request)
        return SearchImagesResult(
            items: items,
            pageInfo: PageInfo(
                isEnd: false,
                pageableCount: 10000,
                totalCount: 10000
            )
        )
    }
}

struct PreviewLoadBookmarksUseCase: LoadBookmarksUseCase {
    func callAsFunction() async throws -> [ImageItem] {
        []
    }
}

struct PreviewToggleBookmarkUseCase: ToggleBookmarkUseCase {
    func callAsFunction(item: ImageItem) async throws {
    }
}
