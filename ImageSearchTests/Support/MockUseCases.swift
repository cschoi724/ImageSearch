//
//  MockUseCases.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/7/25.
//

import Foundation
@testable import ImageSearch

final class MockSearchImagesUseCase: SearchImagesUseCase {
    private(set) var callCount = 0
    private(set) var receivedRequests: [SearchImagesRequest] = []
    var result: Result<SearchImagesResult, Error> = .failure(MockError.stub)

    func callAsFunction(_ request: SearchImagesRequest) async throws -> SearchImagesResult {
        callCount += 1
        receivedRequests.append(request)
        switch result {
        case .success(let value):
            return value
        case .failure(let error):
            throw error
        }
    }
}

final class MockLoadBookmarksUseCase: LoadBookmarksUseCase {
    private(set) var callCount = 0
    var result: Result<[ImageItem], Error> = .failure(MockError.stub)

    func callAsFunction() async throws -> [ImageItem] {
        callCount += 1
        switch result {
        case .success(let value):
            return value
        case .failure(let error):
            throw error
        }
    }
}

final class MockToggleBookmarkUseCase: ToggleBookmarkUseCase {
    private(set) var callCount = 0
    private(set) var receivedItems: [ImageItem] = []
    var error: Error?

    func callAsFunction(item: ImageItem) async throws {
        callCount += 1
        receivedItems.append(item)
        if let error = error {
            throw error
        }
    }
}

enum MockError: Error {
    case stub
    case deallocated
}
