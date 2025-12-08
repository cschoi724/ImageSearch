//
//  SearchImageRepositoryTests.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import XCTest
@testable import ImageSearch

final class SearchImageRepositoryTests: XCTestCase {

    private var mockRemote: MockSearchImageRemoteDataSource!
    private var sut: SearchImageRepository!

    override func setUp() {
        super.setUp()
        mockRemote = MockSearchImageRemoteDataSource()
        sut = DefaultSearchImageRepository(remote: mockRemote)
    }

    override func tearDown() {
        mockRemote = nil
        sut = nil
        super.tearDown()
    }

    // 성공 케이스: RemoteDataSource DTO 가 도메인 모델로 정상 매핑되는지 확인
    func test_searchImages_returnsMappedDomainModelOnSuccess() async throws {
        let dto = MockDTO.searchResponseSingle
        mockRemote.result = .success(dto)

        let request = SearchImagesRequest(
            query: "cat",
            sort: "accuracy",
            page: 1,
            size: 10
        )

        let result = try await sut.searchImages(request: request)

        XCTAssertEqual(result.items.count, dto.documents.count)
        XCTAssertEqual(result.pageInfo.isEnd, dto.meta.isEnd)

        guard let firstDTO = dto.documents.first,
              let firstItem = result.items.first else {
            return XCTFail("아이템이 비어있음")
        }

        XCTAssertEqual(firstItem.width, firstDTO.width)
        XCTAssertEqual(firstItem.height, firstDTO.height)
        XCTAssertEqual(firstItem.displaySiteName, firstDTO.displaySiteName)
    }

    // 실패 케이스: RemoteDataSource 에서 발생한 에러가 그대로 전달되는지 확인
    func test_searchImages_propagatesErrorFromRemote() async {
        struct DummyError: Error {}
        mockRemote.result = .failure(DummyError())

        let request = SearchImagesRequest(
            query: "cat",
            sort: "accuracy",
            page: 1,
            size: 10
        )

        do {
            _ = try await sut.searchImages(request: request)
            XCTFail("에러가 발생해야 함")
        } catch is DummyError {
            // DummyError 가 그대로 전달되면 성공
        } catch {
            XCTFail("DummyError 가 그대로 전달되어야 함, 받은 에러: \(error)")
        }
    }
}
