//
//  CoreDataOperations.swift
//  Stashfin
//
//  Created by Mac on 26/09/19.
//  Copyright © 2019 Mac. All rights reserved.
//


import UIKit
import CoreData

class CoreDataOperations {
    
    private static var instance: CoreDataOperations?
    
    static func shared() -> CoreDataOperations{
        if instance == nil {
            instance = CoreDataOperations()
        }
        return instance!
    }
    
    func createUpdateRecord(predicate: NSPredicate, entityName: String, success:@escaping (_ responseObject: NSManagedObject) -> Void) {
        
        let context = AppDelegate.instance.getContext()
        
        let fetchRequest: NSFetchRequest<NSFetchRequestResult> = NSFetchRequest(entityName: entityName)
        fetchRequest.predicate = predicate
        
        do {
            let records = try context.fetch(fetchRequest)
            let record: NSManagedObject
            
            if !records.isEmpty {
                record = records[0] as! NSManagedObject
            }
            else {
                let entity = NSEntityDescription.entity(forEntityName: entityName, in: context)
                record = NSManagedObject(entity: entity!, insertInto: context)
            }
            
            success(record)
        }
        catch { }
    }
    
    func fetchAllRecords(predicate: NSPredicate, entityName: String, success:@escaping (_ responseObject: [NSManagedObject]?) -> Void) {
        
        let context = AppDelegate.instance.getContext()
        
        let fetchRequest: NSFetchRequest<NSFetchRequestResult> = NSFetchRequest(entityName: entityName)
        fetchRequest.predicate = predicate
        
        do {
            if let records = try context.fetch(fetchRequest) as? [NSManagedObject] {
                success(records)
            }
            else { success(nil) }
        }
        catch { success(nil) }
    }
    
    func fetchSingleRecord(predicate: NSPredicate, entityName: String, success:@escaping (_ responseObject: NSManagedObject?) -> Void) {
        
        fetchAllRecords(predicate: predicate, entityName: entityName) { records in
            
            if let records = records, !records.isEmpty {
                success(records[0])
            }
            else { success(nil) }
        }
    }
    
    func deleteAllRecords(predicate: NSPredicate, entityName: String) {
        
        fetchAllRecords(predicate: predicate, entityName: entityName) { records in
            
            if let records = records, !records.isEmpty {
                let context = AppDelegate.instance.getContext()
                                
                for record in records {
                    context.delete(record)
                }
                AppDelegate.instance.saveContext()
            }
        }
    }
    
    func saveHelpVideoDetailInDB(pageName: String, completeStatus: Bool) {
        
        if let custID = StoredData.shared().getCustomerID()
        {
            let predicate = NSPredicate(format: "(\(CDHelpVideosAttributes.userID) == %@) AND (\(CDHelpVideosAttributes.pageName) == %@)", custID, pageName)
            let entityName = String(describing: CDHelpVideos.self)
            
            CoreDataOperations.shared().createUpdateRecord(predicate: predicate, entityName: entityName, success: { (record) in
                
                if let tObject = record as? CDHelpVideos {
                    tObject.userID = custID
                    tObject.pageName = pageName
                    
                    //we need to increase counter of click for respective page name
                    tObject.click += 1
                    
                    //if user complete that particular video, if for any page we already update complete counter to 1 then don't set 0 next time for same video.
                    if tObject.completeStatus != true {
                        tObject.completeStatus = completeStatus
                    }
                    
                    AppDelegate.instance.saveContext()
                }
            })
        }
    }
    
    func fetchAllHelpVideoDetail() -> [HelpVideosModel] {

        var modelArray: [HelpVideosModel] = []
        
        if let custID = StoredData.shared().getCustomerID()
        {
            let predicate = NSPredicate(format: "(\(CDHelpVideosAttributes.userID) == %@)", custID)
            let entityName = String(describing: CDHelpVideos.self)

            CoreDataOperations.shared().fetchAllRecords(predicate: predicate, entityName: entityName) { records in
                
                if let records = records, !records.isEmpty
                {
                    for record in records {
                        if let record = record as? CDHelpVideos, let pageName = record.pageName  {
                            modelArray.append(HelpVideosModel(page_name: pageName, complete_status: record.completeStatus == true ? 1 : 0, click: record.click))
                        }
                    }
                }
            }
        }
        
        return modelArray
    }
    
    func deleteAllHelpVideoDetail(ForLoggedinUser: Bool = true) {
        if let custID = StoredData.shared().getCustomerID()
        {
            var predicate: NSPredicate
            
            if ForLoggedinUser {
                predicate = NSPredicate(format: "(\(CDHelpVideosAttributes.userID) == %@)", custID)
            }
            else {
                predicate = NSPredicate(format: "(\(CDHelpVideosAttributes.userID) != %@)", custID)
            }
            
            let entityName = String(describing: CDHelpVideos.self)
            
            CoreDataOperations.shared().deleteAllRecords(predicate: predicate, entityName: entityName)
        }
    }
    
    func saveTxnDetailInDB(pageNo: Int64, listModelObj: Data? = nil) {
        
        if let custID = StoredData.shared().getCustomerID()
        {
            let predicate = NSPredicate(format: "(\(CDTransactionsAttributes.userID) == %@) AND (\(CDTransactionsAttributes.pageNumber) == %d)", custID, pageNo)
            let entityName = String(describing: CDTransactions.self)
            
            CoreDataOperations.shared().createUpdateRecord(predicate: predicate, entityName: entityName, success: { (record) in
                
                if let tObject = record as? CDTransactions {
                    tObject.listData = listModelObj as AnyObject
                    tObject.userID = custID
                    tObject.pageNumber = pageNo
                    
                    AppDelegate.instance.saveContext()
                }
            })
        }
    }
    
    func deleteAllTxnDetail() {
        if let custID = StoredData.shared().getCustomerID()
        {
            let predicate = NSPredicate(format: "(\(CDTransactionsAttributes.userID) == %@)", custID)
            let entityName = String(describing: CDTransactions.self)
            
            CoreDataOperations.shared().deleteAllRecords(predicate: predicate, entityName: entityName)
        }
    }
}
