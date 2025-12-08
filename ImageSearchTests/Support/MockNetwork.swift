//
//  MockNetwork.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import Foundation
@testable import ImageSearch

final class MockURLProtocol: URLProtocol {
    static var receivedRequest: URLRequest?
    static var response: HTTPURLResponse?
    static var data: Data?
    static var error: Error?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        MockURLProtocol.receivedRequest = request
        
        if let error = Self.error {
            client?.urlProtocol(self, didFailWithError: error)
            return
        }
        
        if let response = Self.response {
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        }
        
        if let data = Self.data {
            client?.urlProtocol(self, didLoad: data)
        }
        
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {
    }
}

struct MockAdapter: NetworkRequestAdapter {
    let key: String

    func adapt(_ request: URLRequest) -> URLRequest {
        var request = request
        request.addValue(key, forHTTPHeaderField: "Authorization")
        return request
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

