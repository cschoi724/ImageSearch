//
//  BookmarkLocalDataSourceTests.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import XCTest
import CoreData
@testable import ImageSearch

final class BookmarkLocalDataSourceTests: XCTestCase {

    private var coreDataStack: CoreDataStack!
    private var sut: BookmarkLocalDataSource!

    override func setUpWithError() throws {
        try super.setUpWithError()
        coreDataStack = CoreDataStack(
            name: "ImageSearch",
            storeType: .inMemory
        )
        sut = CoreDataBookmarkLocalDataSource(coreDataStack: coreDataStack)
    }

    override func tearDownWithError() throws {
        sut = nil
        coreDataStack = nil
        try super.tearDownWithError()
    }

    // 북마크를 저장한 뒤 다시 조회하면 동일한 아이템이 반환되는지 확인
    func test_saveBookmark_thenLoadBookmarks_returnsSavedItem() async throws {
        let item = MockItem.image

        try await sut.saveBookmark(item)
        let bookmarks = try await sut.loadBookmarks()

        XCTAssertEqual(bookmarks.count, 1)
        XCTAssertEqual(bookmarks.first?.id, item.id)
        XCTAssertEqual(bookmarks.first?.imageUrl, item.imageUrl)
        XCTAssertEqual(bookmarks.first?.thumbnailUrl, item.thumbnailUrl)
    }

    // 같은 id 로 다시 저장했을 때 기존 레코드를 갱신하는지 확인
    func test_saveBookmark_withSameId_updatesExistingEntity() async throws {
        let original = MockItem.makeItem(
            id: "1",
            imageUrl: "https://example.com/old.jpg"
        )
        let updated = MockItem.makeItem(
            id: "1",
            imageUrl: "https://example.com/new.jpg"
        )

        try await sut.saveBookmark(original)
        try await sut.saveBookmark(updated)
        let bookmarks = try await sut.loadBookmarks()

        XCTAssertEqual(bookmarks.count, 1)
        XCTAssertEqual(bookmarks.first?.id, updated.id)
        XCTAssertEqual(bookmarks.first?.imageUrl, updated.imageUrl)
    }

    // 북마크 삭제 후 조회했을 때 더 이상 목록에 없는지 확인
    func test_removeBookmark_removesItemFromStore() async throws {
        let item1 = MockItem.sampleImages[0]
        let item2 = MockItem.sampleImages[1]

        try await sut.saveBookmark(item1)
        try await sut.saveBookmark(item2)

        try await sut.removeBookmark(id: item1.id)
        let bookmarks = try await sut.loadBookmarks()

        XCTAssertEqual(bookmarks.count, 1)
        XCTAssertEqual(bookmarks.first?.id, item2.id)
    }

    // 북마크 여부 조회가 올바른 결과를 반환하는지 확인
    func test_isBookmarked_returnsTrueAfterSave() async throws {
        let item = MockItem.image

        let before = try await sut.isBookmarked(id: item.id)
        try await sut.saveBookmark(item)
        let after = try await sut.isBookmarked(id: item.id)

        XCTAssertFalse(before)
        XCTAssertTrue(after)
    }

    // 북마크가 없을 때 isBookmarked 가 false 를 반환하는지 확인
    func test_isBookmarked_returnsFalseWhenItemDoesNotExist() async throws {
        let result = try await sut.isBookmarked(id: "not-exist")

        XCTAssertFalse(result)
    }
}
