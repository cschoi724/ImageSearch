//
//  SearchImagesUseCaseTests.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/7/25.
//

import XCTest
@testable import ImageSearch

final class SearchImagesUseCaseTests: XCTestCase {

    // 지정한 개수만 이미지를 반환한다
    func test_returns_expected_count() async throws {
        let repository = DummySearchImageRepository()
        let useCase = DefaultSearchImagesUseCase(repository: repository)

        let request = SearchImagesRequest(
            query: "cat",
            sort: "accuracy",
            page: 1,
            size: 5
        )

        let result = try await useCase(request)

        XCTAssertEqual(result.items.count, 5)
    }

    // 요청 값이 레포지토리에 그대로 전달된다
    func test_passes_request_to_repository() async throws {
        let repository = RecordingSearchImageRepository()
        let useCase = DefaultSearchImagesUseCase(repository: repository)

        let request = SearchImagesRequest(
            query: "dog",
            sort: "recency",
            page: 3,
            size: 20
        )

        _ = try await useCase(request)

        XCTAssertEqual(repository.lastRequest?.query, "dog")
        XCTAssertEqual(repository.lastRequest?.sort, "recency")
        XCTAssertEqual(repository.lastRequest?.page, 3)
        XCTAssertEqual(repository.lastRequest?.size, 20)
    }

    // 레포지토리가 반환한 값을 그대로 전달한다
    func test_returns_repository_result() async throws {
        let expectedItems = MockItem.sampleImages
        let expectedPageInfo = MockItem.pageInfo

        let expectedResult = SearchImagesResult(
            items: expectedItems,
            pageInfo: expectedPageInfo
        )

        let repository = StubSearchImageRepository(result: expectedResult)
        let useCase = DefaultSearchImagesUseCase(repository: repository)

        let request = SearchImagesRequest(
            query: "cat",
            sort: "accuracy",
            page: 1,
            size: 2
        )

        let result = try await useCase(request)

        XCTAssertEqual(result, expectedResult)
    }

    // 실패 전달 테스트
    func test_propagates_error() async throws {
        let repository = FailingSearchImageRepository()
        let useCase = DefaultSearchImagesUseCase(repository: repository)

        do {
            let request = SearchImagesRequest(
                query: "cat",
                sort: "accuracy",
                page: 1,
                size: 5
            )
            _ = try await useCase(request)
            XCTFail("실패해야 함")
        } catch {
            XCTAssertNotNil(error)
        }
    }
}
