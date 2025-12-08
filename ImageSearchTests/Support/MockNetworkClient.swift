//
//  MockNetworkClient.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import Foundation
@testable import ImageSearch

final class MockNetworkClient: NetworkClient {

    var result: Result<Data, Error>!

    func request<T>(_ endpoint: APIRequest, decoder: JSONDecoder) async throws -> T where T : Decodable {
        let data = try result.get()
        return try decoder.decode(T.self, from: data)
    }

    func requestData(_ endpoint: APIRequest) async throws -> Data {
        return try result.get()
    }
}
