//
//  ImageItemEntity.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import CoreData

@objc(ImageItemEntity)
final class ImageItemEntity: NSManagedObject {
    @NSManaged var id: String
    @NSManaged var collection: String
    @NSManaged var thumbnailUrl: String
    @NSManaged var imageUrl: String
    @NSManaged var width: Int64
    @NSManaged var height: Int64
    @NSManaged var displaySiteName: String?
    @NSManaged var docUrl: String?
    @NSManaged var datetime: String?
    @NSManaged var createdAt: Date
}

extension ImageItemEntity {

    @nonobjc
    class func fetchRequest() -> NSFetchRequest<ImageItemEntity> {
        NSFetchRequest<ImageItemEntity>(entityName: "ImageItemEntity")
    }
}

extension ImageItemEntity {
    func toDomain() -> ImageItem {
        ImageItem(
            id: id,
            collection: collection,
            thumbnailUrl: thumbnailUrl,
            imageUrl: imageUrl,
            width: Int(width),
            height: Int(height),
            displaySiteName: displaySiteName,
            docUrl: docUrl,
            datetime: datetime
        )
    }

    func update(from item: ImageItem) {
        id = item.id
        collection = item.collection
        thumbnailUrl = item.thumbnailUrl
        imageUrl = item.imageUrl
        width = Int64(item.width)
        height = Int64(item.height)
        displaySiteName = item.displaySiteName
        docUrl = item.docUrl
        datetime = item.datetime
    }
}
