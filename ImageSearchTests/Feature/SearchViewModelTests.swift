//
//  SearchViewModelTests.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/7/25.
//

import XCTest
@testable import ImageSearch

@MainActor
final class SearchViewModelTests: XCTestCase {

    private func makeViewModel(
        search: MockSearchImagesUseCase = .init(),
        loadBookmarks: MockLoadBookmarksUseCase = .init(),
        toggleBookmark: MockToggleBookmarkUseCase = .init()
    ) -> (SearchViewModel, MockSearchImagesUseCase, MockLoadBookmarksUseCase, MockToggleBookmarkUseCase) {
        let environment = SearchViewModel.Environment(
            searchImagesUseCase: search,
            loadBookmarksUseCase: loadBookmarks,
            toggleBookmarkUseCase: toggleBookmark
        )
        let viewModel = SearchViewModel(environment: environment)
        return (viewModel, search, loadBookmarks, toggleBookmark)
    }

    // onAppear 에서 북마크 로드가 호출되는지 확인
    func test_onAppear_loadsBookmarks() async throws {
        let (viewModel, _, loadBookmarks, _) = makeViewModel()

        XCTAssertEqual(loadBookmarks.callCount, 0)

        viewModel.send(.onAppear)

        try await Task.sleep(nanoseconds: 50_000_000)

        XCTAssertEqual(loadBookmarks.callCount, 1)
    }

    // 첫 페이지 검색 응답은 검색 리스트를 교체하는지 확인
    func test_searchResponse_firstPage_replacesItems() {
        let (viewModel, _, _, _) = makeViewModel()

        viewModel.send(.searchResponse(.success(MockItem.searchResult)))

        XCTAssertEqual(viewModel.state.searchItems.count, MockItem.sampleImages.count)
        XCTAssertEqual(viewModel.state.searchItems.map { $0.id }, MockItem.sampleImages.map { $0.id })
        XCTAssertFalse(viewModel.state.isLoading)
        XCTAssertNil(viewModel.state.errorMessage)
    }

    // 북마크 로드 후 검색어에 따라 필터링되는지 확인
    func test_bookmarksLoaded_updatesAllAndFilteredBookmarks() {
        let (viewModel, _, _, _) = makeViewModel()

        let items = MockItem.sampleImages

        viewModel.send(.bookmarksLoaded(.success(items)))

        XCTAssertEqual(viewModel.state.allBookmarkItems.count, items.count)
        XCTAssertEqual(viewModel.state.bookmarkItems.count, items.count)

        viewModel.send(.queryChanged("site1"))

        XCTAssertEqual(viewModel.state.bookmarkItems.count, 1)
        XCTAssertEqual(viewModel.state.bookmarkItems.first?.id, "1")
    }

    // 북마크 토글 시 allBookmarkItems 와 searchItems 가 업데이트되는지 확인
    func test_toggleBookmark_updatesAllBookmarkAndSearchItems() async throws {
        let (viewModel, _, _, toggle) = makeViewModel()

        let image = MockItem.image
        let result = SearchImagesResult(items: [image], pageInfo: MockItem.pageInfo)

        viewModel.send(.searchResponse(.success(result)))

        XCTAssertEqual(viewModel.state.searchItems.count, 1)
        XCTAssertEqual(viewModel.state.allBookmarkItems.count, 0)
        XCTAssertEqual(viewModel.state.searchItems.first?.isBookmarked, false)

        guard let item = viewModel.state.searchItems.first else {
            XCTFail("아이템이 비어있으면 안됨.")
            return
        }

        viewModel.send(.toggleBookmark(item))

        try await Task.sleep(nanoseconds: 50_000_000)

        XCTAssertEqual(toggle.callCount, 1)
        XCTAssertEqual(viewModel.state.allBookmarkItems.count, 1)
        XCTAssertEqual(viewModel.state.allBookmarkItems.first?.id, image.id)
        XCTAssertEqual(viewModel.state.searchItems.first?.isBookmarked, true)
    }
}
