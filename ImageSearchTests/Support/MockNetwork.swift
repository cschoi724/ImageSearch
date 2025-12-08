//
//  MockNetwork.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import Foundation
@testable import ImageSearch

final class MockURLProtocol: URLProtocol {
    static var response: HTTPURLResponse?
    static var data: Data?
    static var error: Error?

    override class func canInit(with request: URLRequest) -> Bool {
        return true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        return request
    }

    override func startLoading() {
        if let error = MockURLProtocol.error {
            client?.urlProtocol(self, didFailWithError: error)
            return
        }

        if let response = MockURLProtocol.response {
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        }

        if let data = MockURLProtocol.data {
            client?.urlProtocol(self, didLoad: data)
        }

        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {
    }
}

struct DummyEndpoint: APIRequest {
    var baseURL: URL { URL(string: "https://example.com")! }
    var path: String { "/test" }
    var method: HTTPMethod { .get }
    var headers: [String: String] { [:] }
    var queryItems: [URLQueryItem] { [] }
    var body: Data? { nil }
}

struct StubResponse: Decodable, Equatable {
    let value: String
}
