//
//  KakaoAPIError.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import Foundation

struct KakaoAPIErrorResponse: Decodable {
    let errorType: String
    let message: String
}

public enum KakaoAPIError: LocalizedError, Equatable {
    case serverError(errorType: String, message: String)
    case unknown(statusCode: Int)

    public var errorDescription: String? {
        switch self {
        case let .serverError(type, message):
            return "[\(type)] \(message)"
        case let .unknown(statusCode):
            return "알 수 없는 오류 (HTTP \(statusCode))"
        }
    }
}

enum KakaoAPIErrorMapper {
    static func map(_ error: Error) -> Error {
        guard case let NetworkError.statusCode(status, data) = error else {
            return error
        }

        guard let data,
              let body = try? JSONDecoder().decode(KakaoAPIErrorResponse.self, from: data)
        else {
            return KakaoAPIError.unknown(statusCode: status)
        }
        
        return KakaoAPIError.serverError(
            errorType: body.errorType,
            message: body.message
        )
    }
}
