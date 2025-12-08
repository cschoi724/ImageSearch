//
//  KakaoAPIKeyAdapter.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import Foundation

public struct KakaoAPIKeyAdapter: NetworkRequestAdapter {
    private let apiKey: String

    public init(apiKey: String) {
        self.apiKey = apiKey
    }

    public func adapt(_ request: URLRequest) -> URLRequest {
        var request = request
        if request.url?.host == "dapi.kakao.com" {
            var headers = request.allHTTPHeaderFields ?? [:]
            headers["Authorization"] = "KakaoAK \(apiKey)"
            request.allHTTPHeaderFields = headers
        }
        return request
    }
}
