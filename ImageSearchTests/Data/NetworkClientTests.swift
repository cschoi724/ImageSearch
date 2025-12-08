//
//  NetworkClientTests.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import XCTest
@testable import ImageSearch

final class NetworkClientTests: XCTestCase {
    private var sut: NetworkClient!
    private var session: URLSession!

    override func setUp() {
        super.setUp()

        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]

        session = URLSession(configuration: configuration)
        sut = DefaultNetworkClient(session: session, logger: nil)
    }

    override func tearDown() {
        sut = nil
        session = nil

        MockURLProtocol.response = nil
        MockURLProtocol.data = nil
        MockURLProtocol.error = nil

        super.tearDown()
    }

    // 성공 케이스: 200 응답을 정상 디코딩하는지 확인
    func test_request_decodesResponseOnSuccess() async throws {
        let json = MockJSON.hello
        let url = URL(string: "https://example.com/test")!

        MockURLProtocol.response = HTTPURLResponse(
            url: url,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )
        MockURLProtocol.data = json

        let endpoint = DummyEndpoint()

        let result: StubResponse = try await sut.request(endpoint, decoder: JSONDecoder())

        XCTAssertEqual(result, StubResponse(value: "hello"))
    }

    // 실패 케이스: 500 같은 비정상 statusCode 가 NetworkError.statusCode 로 매핑되는지 확인
    func test_request_throwsStatusCodeErrorOnServerError() async {
        let url = URL(string: "https://example.com/test")!

        MockURLProtocol.response = HTTPURLResponse(
            url: url,
            statusCode: 500,
            httpVersion: nil,
            headerFields: nil
        )
        MockURLProtocol.data = Data()

        let endpoint = DummyEndpoint()

        do {
            let _: StubResponse = try await sut.request(endpoint, decoder: JSONDecoder())
            XCTFail("에러가 발생해야 함")
        } catch let error as NetworkError {
            switch error {
            case .statusCode(let code, _):
                XCTAssertEqual(code, 500)
            default:
                XCTFail("statusCode 에러가 아니면 실패: \(error)")
            }
        } catch {
            XCTFail("예상치 못한 에러: \(error)")
        }
    }

    // 실패 케이스: URLError 가 NetworkError.transport 로 매핑되는지 확인
    func test_request_throwsTransportErrorOnURLError() async {
        MockURLProtocol.error = URLError(.notConnectedToInternet)
        MockURLProtocol.response = nil
        MockURLProtocol.data = nil

        let endpoint = DummyEndpoint()

        do {
            let _: StubResponse = try await sut.request(endpoint, decoder: JSONDecoder())
            XCTFail("에러가 발생해야 함")
        } catch let error as NetworkError {
            switch error {
            case .transport(let urlError):
                XCTAssertEqual(urlError.code, .notConnectedToInternet)
            default:
                XCTFail("transport 에러가 아니면 실패: \(error)")
            }
        } catch {
            XCTFail("예상치 못한 에러: \(error)")
        }
    }
}
