//
//  AlamofireNetworkClient.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import Foundation
import Alamofire

public final class AlamofireNetworkClient: NetworkClient {
    private let session: Session
    private let logger: NetworkLogger?
    
    public init(
        configuration: URLSessionConfiguration = .default,
        adapter: NetworkRequestAdapter? = nil,
        logger: NetworkLogger? = ConsoleNetworkLogger()
    ) {
        self.logger = logger
        
        if let adapter {
            let interceptor = AFRequestInterceptorBridge(adapter: adapter)
            self.session = Session(
                configuration: configuration,
                interceptor: interceptor
            )
        } else {
            self.session = Session(configuration: configuration)
        }
    }
}

extension AlamofireNetworkClient: @unchecked Sendable {

    public func request<T: Decodable>(
        _ endpoint: APIRequest,
        decoder: JSONDecoder = JSONDecoder()
    ) async throws -> T {
        let data = try await requestData(endpoint)
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw NetworkError.decoding(error, data)
        }
    }

    public func requestData(_ endpoint: APIRequest) async throws -> Data {
        let urlRequest = try endpoint.buildURLRequest()
        logger?.willSend(urlRequest)

        return try await withCheckedThrowingContinuation { continuation in
            session.request(urlRequest)
                .validate()
                .responseData { response in

                    switch response.result {
                    case .success(let data):
                        if let http = response.response {
                            self.logger?.didReceive(data, response: http)
                        }
                        continuation.resume(returning: data)

                    case .failure(let afError):
                        if let http = response.response {
                            let data = response.data
                            let error = NetworkError.statusCode(http.statusCode, data)
                            self.logger?.didFail(error, response: http)
                            continuation.resume(throwing: error)
                            return
                        }

                        if let urlError = afError.underlyingError as? URLError {
                            continuation.resume(throwing: NetworkError.transport(urlError))
                            return
                        }

                        continuation.resume(throwing: afError)
                    }
                }
        }
    }
}

private final class AFRequestInterceptorBridge: RequestInterceptor {
    private let adapter: NetworkRequestAdapter

    init(adapter: NetworkRequestAdapter) {
        self.adapter = adapter
    }

    func adapt(
        _ urlRequest: URLRequest,
        for session: Session,
        completion: @escaping (Result<URLRequest, Error>) -> Void
    ) {
        let adapted = adapter.adapt(urlRequest)
        completion(.success(adapted))
    }
}
