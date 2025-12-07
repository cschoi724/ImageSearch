//
//  MockSearchImageRepository.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/7/25.
//

@testable import ImageSearch

final class DummySearchImageRepository: SearchImageRepository {

    func searchImages(request: SearchImagesRequest) async throws -> SearchImagesResult {

        let items = MockItem.sampleImages
        let pageInfo = MockItem.pageInfo
        return SearchImagesResult(items: items, pageInfo: pageInfo)
    }
}

final class RecordingSearchImageRepository: SearchImageRepository {

    private(set) var lastRequest: SearchImagesRequest?

    func searchImages(request: SearchImagesRequest) async throws -> SearchImagesResult {
        lastRequest = request

        return SearchImagesResult(items: [], pageInfo: MockItem.pageInfo)
    }
}

final class StubSearchImageRepository: SearchImageRepository {

    private let result: SearchImagesResult

    init(result: SearchImagesResult) {
        self.result = result
    }

    func searchImages(request: SearchImagesRequest) async throws -> SearchImagesResult {
        result
    }
}

final class FailingSearchImageRepository: SearchImageRepository {

    enum StubError: Error { case forced }

    func searchImages(request: SearchImagesRequest) async throws -> SearchImagesResult {
        throw StubError.forced
    }
}
