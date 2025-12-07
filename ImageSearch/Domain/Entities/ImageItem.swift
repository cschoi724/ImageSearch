//
//  ImageItem.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/7/25.
//

public struct ImageItem: Identifiable, Equatable, Hashable {
    public let id: String
    public let collection: String
    public let thumbnailUrl: String
    public let imageUrl: String
    public let width: Int
    public let height: Int
    public let displaySiteName: String?
    public let docUrl: String?
    public let datetime: String?

    public init(
        id: String,
        collection: String,
        thumbnailUrl: String,
        imageUrl: String,
        width: Int,
        height: Int,
        displaySiteName: String?,
        docUrl: String?,
        datetime: String?
    ) {
        self.id = id
        self.collection = collection
        self.thumbnailUrl = thumbnailUrl
        self.imageUrl = imageUrl
        self.width = width
        self.height = height
        self.displaySiteName = displaySiteName
        self.docUrl = docUrl
        self.datetime = datetime
    }
}
