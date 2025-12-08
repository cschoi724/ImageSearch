//
//  BookmarkImageRepositoryTests.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import XCTest
@testable import ImageSearch

final class BookmarkImageRepositoryTests: XCTestCase {

    private var mockLocal: MockBookmarkLocalDataSource!
    private var sut: DefaultBookmarkImageRepository!

    override func setUpWithError() throws {
        try super.setUpWithError()
        mockLocal = MockBookmarkLocalDataSource()
        sut = DefaultBookmarkImageRepository(localDataSource: mockLocal)
    }

    override func tearDownWithError() throws {
        sut = nil
        mockLocal = nil
        try super.tearDownWithError()
    }

    // 로컬 데이터소스에서 반환한 북마크 목록을 그대로 반환하는지 확인
    func test_loadBookmarks_returnsLocalDataSourceResult() async throws {
        mockLocal.loadBookmarksReturnValue = MockItem.sampleImages

        let result = try await sut.loadBookmarks()

        XCTAssertEqual(result, MockItem.sampleImages)
        XCTAssertEqual(mockLocal.loadBookmarksCallCount, 1)
    }

    // saveBookmark 호출 시 로컬 데이터소스에 동일한 아이템으로 위임되는지 확인
    func test_saveBookmark_callsLocalDataSource() async throws {
        let item = MockItem.image

        try await sut.saveBookmark(item)

        XCTAssertEqual(mockLocal.saveBookmarkCallCount, 1)
        XCTAssertEqual(mockLocal.lastSavedItem?.id, item.id)
    }

    // removeBookmark 호출 시 로컬 데이터소스에 동일한 id 로 위임되는지 확인
    func test_removeBookmark_callsLocalDataSource() async throws {
        let id = "test-id"

        try await sut.removeBookmark(id: id)

        XCTAssertEqual(mockLocal.removeBookmarkCallCount, 1)
        XCTAssertEqual(mockLocal.lastRemovedID, id)
    }

    // isBookmarked 결과를 로컬 데이터소스 값 그대로 반환하는지 확인
    func test_isBookmarked_returnsLocalDataSourceResult() async throws {
        mockLocal.isBookmarkedReturnValue = true
        let id = "sample-id"

        let result = try await sut.isBookmarked(id: id)

        XCTAssertTrue(result)
        XCTAssertEqual(mockLocal.isBookmarkedCallCount, 1)
        XCTAssertEqual(mockLocal.lastQueriedID, id)
    }
}
