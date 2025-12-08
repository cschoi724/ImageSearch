//
//  AlamofireNetworkClientTests.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import XCTest
@testable import ImageSearch

final class AlamofireNetworkClientTests: XCTestCase {

    private var sut: NetworkClient!

    override func setUp() {
        super.setUp()

        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]

        let adapter = MockAdapter(key: "TEST_KEY")

        sut = AlamofireNetworkClient(
            configuration: config,
            adapter: adapter,
            logger: nil
        )
    }

    override func tearDown() {
        sut = nil
        MockURLProtocol.receivedRequest = nil
        MockURLProtocol.response = nil
        MockURLProtocol.data = nil
        MockURLProtocol.error = nil

        super.tearDown()
    }

    // 성공 케이스: 어댑터가 Authorization 헤더를 정상적으로 추가하는지 확인
    func test_adapter_addsAuthorizationHeader() async throws {
        let url = URL(string: "https://example.com/test")!
        MockURLProtocol.response = HTTPURLResponse(
            url: url,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )
        MockURLProtocol.data = MockJSON.empty

        let endpoint = DummyEndpoint()

        _ = try await sut.requestData(endpoint)

        guard let request = MockURLProtocol.receivedRequest else {
            return XCTFail("요청이 캡처되지 않음")
        }

        let header = request.value(forHTTPHeaderField: "Authorization")
        XCTAssertEqual(header, "TEST_KEY", "Adapter가 헤더를 추가해야 함")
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

        let result: StubResponse = try await sut.request(
            endpoint,
            decoder: JSONDecoder()
        )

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
            let _: StubResponse = try await sut.request(
                endpoint,
                decoder: JSONDecoder()
            )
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
            let _: StubResponse = try await sut.request(
                endpoint,
                decoder: JSONDecoder()
            )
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
