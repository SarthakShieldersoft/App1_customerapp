//
//  RewardsClubDataModel.swift
//  Stashfin
//
//  Created by Kshitij Negi on 10/08/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation

class RewardsClubDataModel: Codable {
    var total_stash_cash : MetadataType?
    var is_stash_customer: Bool?
    var coins_values : [String?]?
    var spin_enable : Bool?
    var refer_eligible : Bool?
    var refer_code : String?
    var msg : String?
    var refer_url : String?
    var firebase_url : String?
    var redirect_url : String?
    var emi_redeem : Bool?
    var voucher_redeem : Bool?
}
