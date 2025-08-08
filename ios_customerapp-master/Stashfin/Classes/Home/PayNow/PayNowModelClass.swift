//
//  PayNowModelClass.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 21/04/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

struct PayNowModelClass : Codable {
    //Overdue
    let dues: Double?
    let overdue: MetadataType?
    let overdue_emi_date: String?
    let emi_date: String?
    let principle: Double?
    let interest: Double?
    let future_emis: [FutureEMIS]?
    let new_charges: [NewCharges]?
    
    struct FutureEMIS: Codable {
        let amount: Double?
    }
    
    struct NewCharges: Codable {
        let name: String?
        let amount: Double?
    }
    
    //EMI
    let total_emi_amount: Double?
    
    //Bills
    let bills: [Bills]?
    let bill_date: String?
    let bill_charges: [BillCharges]?
    let bill_emi_date: String?
    
    struct Bills: Codable {
        let amount: MetadataType?
        let date: String?
        let loan_id: String?
        let emi_amount: Double?
    }
    
    struct BillCharges: Codable {
        let loan_id: String?
        let amount: MetadataType?
    }
    // Waiver
    let waiver_amount: MetadataType?
    let waiver_timer: MetadataType?
    
    //other options
    let foreclose: Double?
    let upi_eligible: Bool?
    
    //Foreclose
    
    let fore_closure_charges: MetadataType?
    let date: String?
    let active_loans_list: [ActiveLoansList]?
    
    struct ActiveLoansList: Codable {
        let amount: MetadataType? 
        let loan_id: String?
    }
    
    //Redeem
    
    let payout: Double?
    let is_redeem_restricted: Bool?
    let redeem_allowed: Double?
    let max_redeem: Double?
}
