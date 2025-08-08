//
//  GFNStoredData.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 21/08/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation

final class GFNStoredData {
    
    //Initializer access level change now
    private static var instance: GFNStoredData?
    
    static func shared() -> GFNStoredData{
        if instance == nil {
            instance = GFNStoredData()
        }
        return instance!
    }
    
    var elev_loc_enable = false
    
    var isCheckedPCR = false
    var isCheckedCreditShield = false
    
    var showPCR = false
    var showCreditShield = false
    
    var customerFlag: CustomerFlag = .FIP
}
