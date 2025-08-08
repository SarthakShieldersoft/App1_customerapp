//
//  RewardsClubDashBoardViewModel.swift
//  Stashfin
//
//  Created by Kshitij Negi on 01/08/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation

class RewardsClubDashBoardViewModel {
    
    var kvItemArray = [keyValueItem]()

    init() {
        let obj0 = keyValueItem(title: "My Referrals", imageName: "myreferral")
        let obj1 = keyValueItem(title: "Redeem Stashcash", imageName: "reedemCoin")
        let obj2 = keyValueItem(title: "My Scratch Cards", imageName: "scratchCards")
        let obj3 = keyValueItem(title: "My Vouchers", imageName: "myVouchers")
        let obj4 = keyValueItem(title: "My Rewards History", imageName: "myRewardsHistory")
        kvItemArray.append(obj0)
        kvItemArray.append(obj1)
        kvItemArray.append(obj2)
        kvItemArray.append(obj3)
        kvItemArray.append(obj4)
    }
    func getMenuArray() -> [keyValueItem]{
        return kvItemArray
    }
    
    
}
