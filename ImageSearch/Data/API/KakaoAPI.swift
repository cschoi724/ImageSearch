//
//  KakaoAPI.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/7/25.
//

import Foundation


public enum KakaoAPI {
    case searchImage(query: String, page: Int, size: Int, sort: String)
}

public extension KakaoAPI {
    static func searchImage(_ request: SearchImagesRequest) -> Self {
        .searchImage(query: request.query, page: request.page, size: request.size, sort: request.sort)
    }
}

extension KakaoAPI: APIRequest {

    public var baseURL: URL {
        URL(string: "https://dapi.kakao.com")!
    }

    public var path: String {
        switch self {
        case .searchImage:
            return "/v2/search/image"
        }
    }

    public var method: HTTPMethod {
        switch self {
        case .searchImage:
            return .get
        }
    }

    public var headers: [String : String] {
        [
            "Content-Type": "application/json"
        ]
    }

    public var queryItems: [URLQueryItem] {
        switch self {
        case let .searchImage(query, page, size, sort):
            return [
                URLQueryItem(name: "query", value: query),
                URLQueryItem(name: "page",  value: String(page)),
                URLQueryItem(name: "size",  value: String(size)),
                URLQueryItem(name: "sort",  value: sort)
            ]
        }
    }

    public var body: Data? {
        return nil
    }

    public typealias Response = Decodable
}
