//
//  ToggleBookmarkUseCaseTests.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/7/25.
//

import XCTest
@testable import ImageSearch

final class ToggleBookmarkUseCaseTests: XCTestCase {

    // 북마크가 되어있지 않으면 저장된다
    func test_saves_when_not_bookmarked() async throws {
        let repository = MockBookmarkImageRepository()
        let useCase = DefaultToggleBookmarkUseCase(repository: repository)
        let item = MockItem.image

        try await useCase(item: item)

        XCTAssertEqual(repository.saveCallCount, 1)
        XCTAssertEqual(repository.removeCallCount, 0)
        XCTAssertTrue(repository.storage.contains(where: { $0.id == item.id }))
    }

    // 이미 북마크되어 있으면 삭제한다
    func test_removes_when_already_bookmarked() async throws {
        let repository = MockBookmarkImageRepository()
        let item = MockItem.image
        repository.storage = [item]

        let useCase = DefaultToggleBookmarkUseCase(repository: repository)

        try await useCase(item: item)

        XCTAssertEqual(repository.saveCallCount, 0)
        XCTAssertEqual(repository.removeCallCount, 1)
        XCTAssertFalse(repository.storage.contains(where: { $0.id == item.id }))
    }

    // isBookmarked 호출 여부 검증
    func test_calls_isBookmarked_once() async throws {
        let repository = MockBookmarkImageRepository()
        let useCase = DefaultToggleBookmarkUseCase(repository: repository)
        let item = MockItem.image

        try await useCase(item: item)

        XCTAssertEqual(repository.isBookmarkedCallCount, 1)
    }
}
