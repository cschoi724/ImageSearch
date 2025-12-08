//
//  SearchImageRemoteDataSource.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import Foundation

protocol SearchImageRemoteDataSource {
    func search(request: SearchImagesRequest) async throws -> SearchResponseDTO<ImageItemDTO>
}

final class DefaultSearchImageRemoteDataSource: SearchImageRemoteDataSource {
    private let client: NetworkClient
    private let decoder: JSONDecoder

    init(
        client: NetworkClient,
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.client = client
        self.decoder = decoder
    }

    func search(request: SearchImagesRequest) async throws -> SearchResponseDTO<ImageItemDTO> {
        do {
            return try await client.request(
                KakaoAPI.searchImage(request),
                decoder: decoder
            )
        } catch {
            throw KakaoAPIErrorMapper.map(error)
        }
    }
}
