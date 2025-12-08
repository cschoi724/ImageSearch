//
//  BookmarkLocalDataSource.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/7/25.
//

import Foundation
import CoreData

protocol BookmarkLocalDataSource {
    func loadBookmarks() async throws -> [ImageItem]
    func saveBookmark(_ item: ImageItem) async throws
    func removeBookmark(id: ImageItem.ID) async throws
    func isBookmarked(id: ImageItem.ID) async throws -> Bool
}

final class CoreDataBookmarkLocalDataSource: BookmarkLocalDataSource {
    
    private let coreDataStack: CoreDataStack
    
    private var context: NSManagedObjectContext {
        coreDataStack.viewContext
    }
    
    init(coreDataStack: CoreDataStack) {
        self.coreDataStack = coreDataStack
    }
}

extension CoreDataBookmarkLocalDataSource {

    public func loadBookmarks() async throws -> [ImageItem] {
        try await withCheckedThrowingContinuation { continuation in
            let context = self.context
            context.perform {
                do {
                    let request: NSFetchRequest<ImageItemEntity> = ImageItemEntity.fetchRequest()
                    request.sortDescriptors = [
                        NSSortDescriptor(key: "createdAt", ascending: false)
                    ]

                    let objects = try context.fetch(request)
                    let items = objects.map { $0.toDomain() }
                    continuation.resume(returning: items)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    public func saveBookmark(_ item: ImageItem) async throws {
        try await withCheckedThrowingContinuation { continuation in
            let context = self.context
            context.perform {
                do {
                    let request: NSFetchRequest<ImageItemEntity> = ImageItemEntity.fetchRequest()
                    request.predicate = NSPredicate(format: "id == %@", item.id)
                    request.fetchLimit = 1

                    let entity: ImageItemEntity
                    if let existing = try context.fetch(request).first {
                        entity = existing
                    } else {
                        entity = ImageItemEntity(context: context)
                        entity.id = item.id
                        entity.createdAt = Date()
                    }

                    entity.update(from: item)

                    if context.hasChanges {
                        try context.save()
                    }
                    continuation.resume()
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    public func removeBookmark(id: ImageItem.ID) async throws {
        try await withCheckedThrowingContinuation { continuation in
            let context = self.context
            context.perform {
                do {
                    let request: NSFetchRequest<ImageItemEntity> = ImageItemEntity.fetchRequest()
                    request.predicate = NSPredicate(format: "id == %@", id)

                    let objects = try context.fetch(request)
                    objects.forEach { context.delete($0) }

                    if context.hasChanges {
                        try context.save()
                    }
                    continuation.resume()
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    public func isBookmarked(id: ImageItem.ID) async throws -> Bool {
        try await withCheckedThrowingContinuation { continuation in
            let context = self.context
            context.perform {
                do {
                    let request: NSFetchRequest<ImageItemEntity> = ImageItemEntity.fetchRequest()
                    request.predicate = NSPredicate(format: "id == %@", id)
                    request.fetchLimit = 1

                    let count = try context.count(for: request)
                    continuation.resume(returning: count > 0)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
}
