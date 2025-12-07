//
//  BookmarkImageRepository.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/7/25.
//

public protocol BookmarkImageRepository {
    func loadBookmarks() async throws -> [ImageItem]
    func saveBookmark(_ item: ImageItem) async throws
    func removeBookmark(id: ImageItem.ID) async throws
    func isBookmarked(id: ImageItem.ID) async throws -> Bool
}
