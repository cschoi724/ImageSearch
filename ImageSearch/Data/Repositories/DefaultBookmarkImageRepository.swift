//
//  DefaultBookmarkImageRepository.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import Foundation

final class DefaultBookmarkImageRepository: BookmarkImageRepository {
    
    private let local: BookmarkLocalDataSource
    
    init(localDataSource: BookmarkLocalDataSource) {
        self.local = localDataSource
    }
    
    func loadBookmarks() async throws -> [ImageItem] {
        try await local.loadBookmarks()
    }
    
    func saveBookmark(_ item: ImageItem) async throws {
        try await local.saveBookmark(item)
    }
    
    func removeBookmark(id: ImageItem.ID) async throws {
        try await local.removeBookmark(id: id)
    }
    
    func isBookmarked(id: ImageItem.ID) async throws -> Bool {
        try await local.isBookmarked(id: id)
    }
}
