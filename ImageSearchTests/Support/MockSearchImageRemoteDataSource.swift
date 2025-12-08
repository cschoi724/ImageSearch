//
//  MockSearchImageRemoteDataSource.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//


import XCTest
@testable import ImageSearch

final class MockSearchImageRemoteDataSource: SearchImageRemoteDataSource {

    var result: Result<SearchResponseDTO<ImageItemDTO>, Error>!

    func search(request: SearchImagesRequest) async throws -> SearchResponseDTO<ImageItemDTO> {
        try result.get()
    }
}
