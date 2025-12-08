//
//  MockBookmarkLocalDataSource.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import Foundation
@testable import ImageSearch

final class MockBookmarkLocalDataSource: BookmarkLocalDataSource {

    var loadBookmarksCallCount = 0
    var loadBookmarksReturnValue: [ImageItem] = []

    func loadBookmarks() async throws -> [ImageItem] {
        loadBookmarksCallCount += 1
        return loadBookmarksReturnValue
    }

    var saveBookmarkCallCount = 0
    var lastSavedItem: ImageItem?

    func saveBookmark(_ item: ImageItem) async throws {
        saveBookmarkCallCount += 1
        lastSavedItem = item
    }

    var removeBookmarkCallCount = 0
    var lastRemovedID: String?

    func removeBookmark(id: ImageItem.ID) async throws {
        removeBookmarkCallCount += 1
        lastRemovedID = id
    }

    var isBookmarkedCallCount = 0
    var isBookmarkedReturnValue = false
    var lastQueriedID: String?

    func isBookmarked(id: ImageItem.ID) async throws -> Bool {
        isBookmarkedCallCount += 1
        lastQueriedID = id
        return isBookmarkedReturnValue
    }
}
