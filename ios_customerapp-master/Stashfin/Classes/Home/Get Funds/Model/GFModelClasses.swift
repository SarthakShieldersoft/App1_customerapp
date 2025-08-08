//
//  GFModelClasses.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 15/03/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation

struct GFSliderModel: Codable {
    let minimum_request_amount: Double?
    let request_amount_increment_step: Double?
    let remaining_loc: Double?
    let low_balance_message: String?
    let request_max_percentage: Double?
}

struct GFTenureModel: Codable{
    let amount: Double?
    let bill_date: String?
    let min_tenure: Int?
    let max_tenure: Int?
    let first_emi_date: String?
    let fcp_fee: MetadataType?
    let fcp_interest: MetadataType?
    let tenure_details: [TenureDetails]?
    
    struct TenureDetails: Codable {
        let tenure: Int?
        let expected_emi_amount: Double?
    }
}

struct GFDisbursalDetailsModel : Codable {
    let final_disbursal_amount: Double?
    let rate_of_interest: Double?
    let processing_fees: MetadataType?
    let upfront_interest: Double?
    let convenience_fees: Double?
    let max_amount: Double?
    let gst: Double?
    let first_emi_date: String?
    let emi_date: String?
    let sanction_letter: String?
    let emi_amount:Double?
    let early_foreclosure_fees: Double?
    let effective_annual_rate: Double?
    let transaction_fee_amount: Double?
    let transaction_rate: MetadataType?
    let total_interest_pay: Double?
    let credit_report_fees: MetadataType?
    let bill_amount: MetadataType?
    let bill_date: String?
    let plan_id: MetadataType?
}

struct GFModel {
    enum TransferMode: String {
        case Bank       = "bank"
        case AmazonPay  = "amazonpay"
    }
}
