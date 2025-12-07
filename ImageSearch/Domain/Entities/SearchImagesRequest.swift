//
//  SearchRequest.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/7/25.
//

public struct SearchImagesRequest: Equatable, Hashable {
    public let query: String
    public let sort: String
    public let page: Int
    public let size: Int

    public init(
        query: String,
        sort: String,
        page: Int,
        size: Int
    ) {
        self.query = query
        self.sort = sort
        self.page = page
        self.size = size
    }
}
