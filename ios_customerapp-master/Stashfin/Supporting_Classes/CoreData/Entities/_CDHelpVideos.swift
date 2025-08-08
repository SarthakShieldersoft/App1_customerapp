// DO NOT EDIT. This file is machine-generated and constantly overwritten.
// Make changes to CDHelpVideos.swift instead.

import Foundation
import CoreData

public enum CDHelpVideosAttributes: String {
    case click = "click"
    case completeStatus = "completeStatus"
    case pageName = "pageName"
    case userID = "userID"
}

open class _CDHelpVideos: NSManagedObject {

    // MARK: - Class methods

    open class func entityName () -> String {
        return "CDHelpVideos"
    }

    open class func entity(managedObjectContext: NSManagedObjectContext) -> NSEntityDescription? {
        return NSEntityDescription.entity(forEntityName: self.entityName(), in: managedObjectContext)
    }

    @nonobjc
    open class func fetchRequest() -> NSFetchRequest<CDHelpVideos> {
        return NSFetchRequest(entityName: self.entityName())
    }

    // MARK: - Life cycle methods

    public override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init(entity: entity, insertInto: context)
    }

    public convenience init?(managedObjectContext: NSManagedObjectContext) {
        guard let entity = _CDHelpVideos.entity(managedObjectContext: managedObjectContext) else { return nil }
        self.init(entity: entity, insertInto: managedObjectContext)
    }

    // MARK: - Properties

    @NSManaged open
    var click: Int64 // Optional scalars not supported

    @NSManaged open
    var completeStatus: Bool // Optional scalars not supported

    @NSManaged open
    var pageName: String?

    @NSManaged open
    var userID: String?

    // MARK: - Relationships

}

