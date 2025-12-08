//
//  SearchImageRemoteDataSourceTests.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import XCTest
@testable import ImageSearch

final class SearchImageRemoteDataSourceTests: XCTestCase {

    private var mockClient: MockNetworkClient!
    private var sut: SearchImageRemoteDataSource!

    override func setUp() {
        super.setUp()
        mockClient = MockNetworkClient()
        sut = DefaultSearchImageRemoteDataSource(client: mockClient)
    }

    override func tearDown() {
        mockClient = nil
        sut = nil
        super.tearDown()
    }

    // 성공 케이스: 정상 데이터 디코딩 확인
    func test_search_returnsDecodedDTOOnSuccess() async throws {
        let json = MockJSON.kakaoSearchSingle

        mockClient.result = .success(json)

        let request = SearchImagesRequest(
            query: "cat", sort: "acuuracy", page: 1, size: 10
        )

        let dto = try await sut.search(request: request)

        XCTAssertEqual(dto.documents.count, 1)
        XCTAssertEqual(dto.meta.isEnd, false)
        XCTAssertEqual(dto.documents.first?.width, 550)
    }

    // 실패 케이스: Kakao API 오류 JSON → KakaoAPIError 로 매핑되는지 확인
    func test_search_mapsKakaoAPIError() async {
        let errorJSON = MockJSON.kakaoError()

        let networkError = NetworkError.statusCode(401, errorJSON)
        mockClient.result = .failure(networkError)

        let request = SearchImagesRequest(
            query: "cat", sort: "acuuracy", page: 1, size: 10
        )

        do {
            _ = try await sut.search(request: request)
            XCTFail("에러가 발생해야 함")
        } catch let error as KakaoAPIError {
            switch error {
            case let .serverError(type, message):
                XCTAssertEqual(type, "AccessDeniedError")
                XCTAssertEqual(message, "wrong appKey format")
            default:
                XCTFail("AccessDeniedError 로 매핑되어야 함")
            }
        } catch {
            XCTFail("KakaoAPIError 외 다른 에러 발생: \(error)")
        }
    }

    // 기타 오류: 매핑 대상이 아닌 error 는 그대로 throw 되는지 확인
    func test_search_propagatesUnknownError() async {
        struct DummyError: Error {}
        mockClient.result = .failure(DummyError())

        let request = SearchImagesRequest(
            query: "cat", sort: "acuuracy", page: 1, size: 10
        )

        do {
            _ = try await sut.search(request: request)
            XCTFail("에러가 발생해야 함")
        } catch is DummyError {
        } catch {
            XCTFail("DummyError 가 그대로 전달되어야 함")
        }
    }
}
