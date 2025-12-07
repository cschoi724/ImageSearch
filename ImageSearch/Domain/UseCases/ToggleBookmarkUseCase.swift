//
//  ToggleBookmarkUseCase.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/7/25.
//

public protocol ToggleBookmarkUseCase {
    func callAsFunction(item: ImageItem) async throws
}

public struct DefaultToggleBookmarkUseCase: ToggleBookmarkUseCase {
    private let repository: BookmarkImageRepository

    public init(repository: BookmarkImageRepository) {
        self.repository = repository
    }

    public func callAsFunction(item: ImageItem) async throws {
        let isBookmarked = try await repository.isBookmarked(id: item.id)

        if isBookmarked {
            try await repository.removeBookmark(id: item.id)
        } else {
            try await repository.saveBookmark(item)
        }
    }
}
