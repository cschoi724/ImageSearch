//
//  MetaDTO.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import Foundation

public struct MetaDTO: Decodable {
    public let totalCount: Int
    public let pageableCount: Int
    public let isEnd: Bool

    enum CodingKeys: String, CodingKey {
        case totalCount = "total_count"
        case pageableCount = "pageable_count"
        case isEnd = "is_end"
    }
}

public extension MetaDTO {
    func toDomain() -> PageInfo {
        PageInfo(
            isEnd: isEnd,
            pageableCount: pageableCount,
            totalCount: totalCount
        )
    }
}
