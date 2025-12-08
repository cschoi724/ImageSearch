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
    
    static func makeItem(id: String, imageUrl: String) -> ImageItem {
        let base = MockItem.image
        return ImageItem(
            id: id,
            collection: base.collection,
            thumbnailUrl: base.thumbnailUrl,
            imageUrl: imageUrl,
            width: base.width,
            height: base.height,
            displaySiteName: base.displaySiteName,
            docUrl: base.docUrl,
            datetime: base.datetime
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
    
    static let kakaoSearchSingle: Data = """
    {
        "meta": {
            "is_end": false,
            "pageable_count": 10,
            "total_count": 100
        },
        "documents": [
            {
                "collection": "news",
                "datetime": "2015-10-30T18:26:02.000+09:00",
                "display_sitename": "SBS연예뉴스",
                "doc_url": "http://v.media.daum.net/v/20151030182602444",
                "height": 700,
                "image_url": "http://t1.daumcdn.net/news/201510/30/SBSfunE/20151030145803324sgul.jpg",
                "thumbnail_url": "https://search1.kakaocdn.net/argon/130x130_85_c/DDSVSo8YGpc",
                "width": 550
            }
        ]
    }
    """.data(using: .utf8)!

    static func kakaoError(type: String = "AccessDeniedError", message: String = "wrong appKey format") -> Data {
        """
        {
            "errorType": "\(type)",
            "message": "\(message)"
        }
        """.data(using: .utf8)!
    }

    static let invalid: Data = """
    {
        "unexpected_field": 123
    }
    """.data(using: .utf8)!
}

enum MockDTO {
    static var imageItem: ImageItemDTO {
        ImageItemDTO(
            collection: "news",
            thumbnailURL: "https://example.com/thumb.jpg",
            imageURL: "https://example.com/image.jpg",
            width: 550,
            height: 700,
            displaySiteName: "SBS연예뉴스",
            docURL: "https://example.com/doc",
            datetime: "2020-01-01T00:00:00.000+09:00"
        )
    }
    
    static var searchMeta: MetaDTO {
        MetaDTO(
            totalCount: 100,
            pageableCount: 10,
            isEnd: false
        )
    }

    static var searchResponseSingle: SearchResponseDTO<ImageItemDTO> {
        SearchResponseDTO(
            documents: [imageItem],
            meta: searchMeta
        )
    }
    
    static var searchResponseMultiple: SearchResponseDTO<ImageItemDTO> {
        SearchResponseDTO(
            documents: [
                imageItem,
                imageItem
            ],
            meta: searchMeta
        )
    }
}
