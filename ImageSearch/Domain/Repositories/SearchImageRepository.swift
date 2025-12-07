//
//  SearchImageRepository.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/7/25.
//

public protocol SearchImageRepository {
    func searchImages(request: SearchImagesRequest) async throws -> SearchImagesResult
}
