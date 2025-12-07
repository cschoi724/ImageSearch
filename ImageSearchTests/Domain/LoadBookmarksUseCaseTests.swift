//
//  LoadBookmarksUseCaseTests.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/7/25.
//

import XCTest
@testable import ImageSearch

final class LoadBookmarksUseCaseTests: XCTestCase {

    // 북마크 목록을 로드하면 저장된 아이템을 그대로 반환한다
    func test_returns_stored_bookmarks() async throws {
        let repository = MockBookmarkImageRepository()
        repository.storage = MockItem.sampleImages

        let useCase = DefaultLoadBookmarksUseCase(repository: repository)

        let result = try await useCase()

        XCTAssertEqual(result, MockItem.sampleImages)
        XCTAssertEqual(repository.loadBookmarksCallCount, 1)
    }

    // 저장된 북마크가 없다면 빈 배열을 반환한다
    func test_returns_empty_when_no_bookmarks() async throws {
        let repository = MockBookmarkImageRepository()
        let useCase = DefaultLoadBookmarksUseCase(repository: repository)

        let result = try await useCase()

        XCTAssertTrue(result.isEmpty)
        XCTAssertEqual(repository.loadBookmarksCallCount, 1)
    }
}
