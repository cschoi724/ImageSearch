//
//  MockBookmarkImageRepository.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/7/25.
//


@testable import ImageSearch

final class MockBookmarkImageRepository: BookmarkImageRepository {

    var storage: [ImageItem] = []

    var loadBookmarksCallCount = 0
    var saveCallCount = 0
    var removeCallCount = 0
    var isBookmarkedCallCount = 0

    func loadBookmarks() async throws -> [ImageItem] {
        loadBookmarksCallCount += 1
        return storage
    }

    func saveBookmark(_ item: ImageItem) async throws {
        saveCallCount += 1
        storage.append(item)
    }

    func removeBookmark(id: ImageItem.ID) async throws {
        removeCallCount += 1
        storage.removeAll { $0.id == id }
    }

    func isBookmarked(id: ImageItem.ID) async throws -> Bool {
        isBookmarkedCallCount += 1
        return storage.contains { $0.id == id }
    }
}
