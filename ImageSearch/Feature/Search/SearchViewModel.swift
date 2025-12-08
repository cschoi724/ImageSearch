//
//  SearchViewModel.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/7/25.
//

import Foundation

@MainActor
final class SearchViewModel: ObservableObject {
    
    struct SearchImageItem: Identifiable, Equatable {
        var id: String { image.id }
        let image: ImageItem
        var isBookmarked: Bool
    }
    
    private struct Pagination {
        let pageSize: Int = 30
        var currentPage: Int = 1
        var hasMore: Bool = true
        
        mutating func reset() {
            currentPage = 1
            hasMore = true
        }
    }
    
    struct State: Equatable {
        var query: String = ""
        var isLoading: Bool = false
        var searchItems: [SearchImageItem] = []
        var bookmarkItems: [SearchImageItem] = []
        var allBookmarkItems: [SearchImageItem] = []
        var errorMessage: String? = nil
    }
    
    enum Action {
        case onAppear
        case queryChanged(String)
        case searchResponse(Result<SearchImagesResult, Error>)
        case bookmarksLoaded(Result<[ImageItem], Error>)
        case toggleBookmark(SearchImageItem)
        case loadNextPage
    }
    
    struct Environment {
        let searchImagesUseCase: SearchImagesUseCase
        let loadBookmarksUseCase: LoadBookmarksUseCase
        let toggleBookmarkUseCase: ToggleBookmarkUseCase
    }
    
    @Published private(set) var state: State = State()
    private let environment: Environment
    private var pagination = Pagination()
    
    // 검색 디바운스용
    private var debounceTask: Task<Void, Never>?
    // 실제 검색 요청용
    private var searchTask: Task<Void, Never>?
    // 북마크 로드용
    private var bookmarksTask: Task<Void, Never>?
    
    init(environment: Environment) {
        self.environment = environment
    }
    
    func send(_ action: Action) {
        reduce(action: action)
    }
}

// MARK: - Reducer
extension SearchViewModel {
    
    private func reduce(action: Action)  {
        switch action {
        case .onAppear:
            reduceOnAppear()
            
        case .queryChanged(let query):
            reduceQueryChanged(query)
            
        case .searchResponse(let result):
            reduceSearchResponse(result)
            
        case .bookmarksLoaded(let result):
            reduceBookmarksLoaded(result)
            
        case .toggleBookmark(let item):
            reduceToggleBookmark(item)
            
        case .loadNextPage:
            reduceLoadNextPage()
        }
    }
    
    private func reduceOnAppear() {
        state.errorMessage = nil
        pagination.reset()
        loadBookmarks()
    }
    
    private func reduceQueryChanged(_ query: String) {
        state.query = query
        state.errorMessage = nil
        pagination.reset()
        
        debounceTask?.cancel()
        
        applyBookmarkFilter(query: query)
        
        if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            state.searchItems = []
            state.isLoading = false
            return
        }
        
        debounceTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            guard !Task.isCancelled else { return }
            await self?.performSearch(query: query, page: 1)
        }
    }
    
    private func reduceSearchResponse(_ result: Result<SearchImagesResult, Error>) {
        state.isLoading = false
        switch result {
        case .success(let response):
            let mapped = response.items.map { item in
                let isBookmarked = state.allBookmarkItems.contains { $0.id == item.id }
                return SearchImageItem(
                    image: item,
                    isBookmarked: isBookmarked
                )
            }

            if pagination.currentPage == 1 {
                state.searchItems = mapped
            } else {
                state.searchItems.append(contentsOf: mapped)
            }

            pagination.hasMore = !response.pageInfo.isEnd
            state.errorMessage = nil

        case .failure(let error):
            if pagination.currentPage == 1 {
                state.searchItems = []
            }
            state.errorMessage = error.localizedDescription
        }
    }
    
    private func reduceBookmarksLoaded(_ result: Result<[ImageItem], Error>) {
        switch result {
        case .success(let items):
            let bookmarkItems = items.map { item in
                SearchImageItem(
                    image: item,
                    isBookmarked: true
                )
            }

            state.allBookmarkItems = bookmarkItems
            applyBookmarkFilter(query: state.query)

            state.searchItems = state.searchItems.map { item in
                var updated = item
                updated.isBookmarked = bookmarkItems.contains { $0.id == item.id }
                return updated
            }

            state.errorMessage = nil
            
        case .failure(let error):
            state.bookmarkItems = []
            state.errorMessage = error.localizedDescription
            print(error.localizedDescription)
        }
    }
    
    private func reduceLoadNextPage() {
        guard state.isLoading == false else { return }
        guard pagination.hasMore else { return }
        let trimmed = state.query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else { return }

        Task { [weak self] in
            guard let self else { return }
            await self.performSearch(
                query: trimmed,
                page: self.pagination.currentPage + 1
            )
        }
    }
    
    private func reduceToggleBookmark(_ item: SearchImageItem) {
        toggleBookmark(item: item)
    }
    
    private func applyBookmarkFilter(query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)

        guard trimmed.isEmpty == false else {
            state.bookmarkItems = state.allBookmarkItems
            return
        }

        let lowercased = trimmed.lowercased()

        state.bookmarkItems = state.allBookmarkItems.filter { item in
            let candidates: [String] = [
                item.image.displaySiteName ?? "",
                item.image.collection,
                item.image.docUrl ?? "",
                item.image.imageUrl,
                item.image.thumbnailUrl
            ]

            return candidates
                .map { $0.lowercased() }
                .contains { $0.contains(lowercased) }
        }
    }
}

// MARK: - Side Effects
extension SearchViewModel {

    private func performSearch(query: String, page: Int) async {
        searchTask?.cancel()

        state.isLoading = true
        pagination.currentPage = page

        let request = SearchImagesRequest(
            query: query,
            sort: "accuracy",
            page: page,
            size: pagination.pageSize
        )

        searchTask = Task { [weak self] in
            guard let self else { return }

            do {
                let result = try await self.environment.searchImagesUseCase(request)
                await MainActor.run {
                    self.send(.searchResponse(.success(result)))
                }
            } catch {
                await MainActor.run {
                    self.send(.searchResponse(.failure(error)))
                }
            }
        }
    }

    private func loadBookmarks() {
        bookmarksTask?.cancel()

        bookmarksTask = Task { [weak self] in
            guard let self else { return }

            do {
                let items = try await self.environment.loadBookmarksUseCase()
                await MainActor.run {
                    self.send(.bookmarksLoaded(.success(items)))
                }
            } catch {
                await MainActor.run {
                    self.send(.bookmarksLoaded(.failure(error)))
                }
            }
        }
    }

    private func toggleBookmark(item: SearchImageItem) {
        Task { [weak self] in
            guard let self else { return }

            let id = item.id
            let isBookmarked = state.allBookmarkItems.contains { $0.id == id }

            do {
                try await self.environment.toggleBookmarkUseCase(item: item.image)
                
                if isBookmarked {
                    state.allBookmarkItems.removeAll { $0.id == id }
                } else {
                    var newItem = item
                    newItem.isBookmarked = true
                    state.allBookmarkItems.append(newItem)
                }

                if let index = state.searchItems.firstIndex(where: { $0.id == id }) {
                    state.searchItems[index].isBookmarked.toggle()
                }

                applyBookmarkFilter(query: state.query)
            } catch {
                state.errorMessage = error.localizedDescription
                print(error.localizedDescription)
            }
        }
    }
}
