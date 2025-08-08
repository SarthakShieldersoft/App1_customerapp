//
//  FCRStatusModel.swift
//  Stashfin
//
//  Created by Kshitij Negi on 08/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation



struct FCRStatusModel : Codable {
    var score_value : String?
    var last_updated_date : String?
    var credit_history : String?
    var status : Bool?
    var message : String?
    var landing_page : String?
    var recommendation : [String?]
    var credit_health : String?
}

struct FCRStatusStaticModel {
    
        let headerTitle = "Your Credit Score"
        let report = "Your Report is not generated yet"
        let title = "Sorry! Your free credit report could not be unlocked , you don't have a credit score yet."
        let subtitle = "Don't worry get a headstart with Stashfin Credit Line Card and build a strong credit footprint the easy way."
        let checkMarkData : [KeyValue]
        let refundText = "Complete your application and get refund upto ₹5,00,000 on your Credit Line Card."
        let buttonText = "Apply Now"
        let helptxt = "Need some help?"
}

struct KeyValue {
    let key = "check_green"
    let value : String
}


