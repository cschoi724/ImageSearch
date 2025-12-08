//
//  CoreDataStack.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import Foundation
import CoreData

final class CoreDataStack {

    enum StoreType {
        case persistent
        case inMemory
    }

    private let container: NSPersistentContainer

    var viewContext: NSManagedObjectContext {
        container.viewContext
    }

    init(
        name: String = "ImageSearch",
        storeType: StoreType = .persistent
    ) {
        container = NSPersistentContainer(name: name)

        if storeType == .inMemory {
            let description = NSPersistentStoreDescription()
            description.type = NSInMemoryStoreType
            container.persistentStoreDescriptions = [description]
        }

        container.loadPersistentStores { _, error in
            if let error {
                assertionFailure("코어데이터 스토어 로드 실패: \(error)")
            }
        }

        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        container.viewContext.automaticallyMergesChangesFromParent = true
    }

    func saveContext() {
        let context = container.viewContext
        guard context.hasChanges else { return }

        do {
            try context.save()
        } catch {
            assertionFailure("코어데이터 저장 실패: \(error)")
        }
    }
}
