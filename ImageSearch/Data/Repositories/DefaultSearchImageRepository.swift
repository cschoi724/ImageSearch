//
//  DefaultSearchImageRepository.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import Foundation

final class DefaultSearchImageRepository: SearchImageRepository {

    let remote: SearchImageRemoteDataSource

    init(remote: SearchImageRemoteDataSource) {
        self.remote = remote
    }

    func searchImages(request: SearchImagesRequest) async throws -> SearchImagesResult {
        let response: SearchResponseDTO<ImageItemDTO> = try await remote.search(request: request)
        let items = response.documents.map { $0.toDomain() }
        let pageInfo = response.meta.toDomain()
        return SearchImagesResult(items: items, pageInfo: pageInfo)
    }
}
