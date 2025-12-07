//
//  PageInfo.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/7/25.
//

public struct PageInfo: Equatable, Hashable {
    public let isEnd: Bool
    public let pageableCount: Int
    public let totalCount: Int

    public init(isEnd: Bool, pageableCount: Int, totalCount: Int) {
        self.isEnd = isEnd
        self.pageableCount = pageableCount
        self.totalCount = totalCount
    }
}
