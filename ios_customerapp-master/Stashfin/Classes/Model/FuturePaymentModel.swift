//
//  FuturePaymentModel.swift
//  Stashfin
//
//  Created by Mac on 11/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import Foundation

class FuturePaymentModel {
    
    struct ConsolidatedEMIs : Codable {
        let emi_due : Double?
        let due : Double?
        let due_date : String?
        let bill_due : String?
        let statement : [Statement]?
        let message : String?
        let landing_page : String?
        let stasheasy_site : String?
    }
    
    struct Statement : Codable {
        let count : String?
        let amount : String?
        let emi_date : String?
        let status : String?
        let data : [Data]?
    }
    
    struct Data : Codable {
        let inst_amount : String?
        let loan_id : String?
        let approved_amount : String?
        let start_date : String?
        let close_date : String?
    }
    
    struct Loan: Codable {
        let id: String?
        let approved_amount: Double?
        let loan_disbursal_date: String?
        let approved_rate: Double?
        let approved_tenure: String?
        let emi_amount: Double?
        let emi_start_date: String?
        let emi_end_date: String?
        let show_loan_agreements: Bool?
        let noc_available: Bool?
    }
}
