// DO NOT EDIT. This file is machine-generated and constantly overwritten.
// Make changes to CDTransactions.swift instead.

import Foundation
import CoreData

public enum CDTransactionsAttributes: String {
    case listData = "listData"
    case pageNumber = "pageNumber"
    case userID = "userID"
}

open class _CDTransactions: NSManagedObject {

    // MARK: - Class methods

    open class func entityName () -> String {
        return "CDTransactions"
    }

    open class func entity(managedObjectContext: NSManagedObjectContext) -> NSEntityDescription? {
        return NSEntityDescription.entity(forEntityName: self.entityName(), in: managedObjectContext)
    }

    @nonobjc
    open class func fetchRequest() -> NSFetchRequest<CDTransactions> {
        return NSFetchRequest(entityName: self.entityName())
    }

    // MARK: - Life cycle methods

    public override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

    public convenience init?(managedObjectContext: NSManagedObjectContext) {
        guard let entity = _CDTransactions.entity(managedObjectContext: managedObjectContext) else { return nil }
        self.init(entity: entity, insertInto: managedObjectContext)
    }

    // MARK: - Properties

    @NSManaged open
    var listData: AnyObject?

    @NSManaged open
    var pageNumber: Int64 // Optional scalars not supported

    @NSManaged open
    var userID: String?

    // MARK: - Relationships

}

