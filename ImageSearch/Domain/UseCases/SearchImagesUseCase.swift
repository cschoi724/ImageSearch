//
//  SearchImagesUseCase.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/7/25.
//

public protocol SearchImagesUseCase {
    func callAsFunction(_ request: SearchImagesRequest) async throws -> SearchImagesResult
}

public struct DefaultSearchImagesUseCase: SearchImagesUseCase {
    private let repository: SearchImageRepository

    public init(repository: SearchImageRepository) {
        self.repository = repository
    }

    public func callAsFunction(_ request: SearchImagesRequest) async throws -> SearchImagesResult {
        try await repository.searchImages(request: request)
    }
}
