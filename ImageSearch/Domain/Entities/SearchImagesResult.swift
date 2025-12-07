//
//  SearchImagesResult.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/7/25.
//

public struct SearchImagesResult: Equatable, Hashable {
    public let items: [ImageItem]
    public let pageInfo: PageInfo
}
