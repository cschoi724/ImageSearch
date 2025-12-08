//
//  MockItem.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/7/25.
//

import Foundation
@testable import ImageSearch

enum MockItem {

    static var image: ImageItem {
        ImageItem(
            id: "0",
            collection: "test",
            thumbnailUrl: "https://example.com/thumb0.jpg",
            imageUrl: "https://example.com/image0.jpg",
            width: 100,
            height: 100,
            displaySiteName: "site0",
            docUrl: "https://example.com/doc0",
            datetime: nil
        )
    }

    static var sampleImages: [ImageItem] {
        (0..<5).map { idx in
            ImageItem(
                id: "\(idx)",
                collection: "test",
                thumbnailUrl: "https://example.com/thumb\(idx).jpg",
                imageUrl: "https://example.com/image\(idx).jpg",
                width: 100,
                height: 100,
                displaySiteName: "site\(idx)",
                docUrl: "https://example.com/doc\(idx)",
                datetime: nil
            )
        }
    }

    static var pageInfo: PageInfo {
        PageInfo(
            isEnd: false,
            pageableCount: 10,
            totalCount: 10
        )
    }

    static var searchResult: SearchImagesResult {
        SearchImagesResult(
            items: sampleImages,
            pageInfo: pageInfo
        )
    }
}

enum MockJSON {
    static let hello: Data = """
    {
        "value": "hello"
    }
    """.data(using: .utf8)!
    
    static let empty: Data = "{}".data(using: .utf8)!
}
