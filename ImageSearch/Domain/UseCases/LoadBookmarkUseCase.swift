//
//  LoadBookmarkUseCase.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/7/25.
//

public protocol LoadBookmarksUseCase {
    func callAsFunction() async throws -> [ImageItem]
}

public struct DefaultLoadBookmarksUseCase: LoadBookmarksUseCase {
    private let repository: BookmarkImageRepository

    public init(repository: BookmarkImageRepository) {
        self.repository = repository
    }

    public func callAsFunction() async throws -> [ImageItem] {
        try await repository.loadBookmarks()
    }
}
