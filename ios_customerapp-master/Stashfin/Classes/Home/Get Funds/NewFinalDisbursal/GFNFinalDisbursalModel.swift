//
//  GFNFinalDisbursalModel.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 15/08/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation

struct TenureConfirmModel : Codable {
    let credit_shield_enable: Bool?
    let pcr_enable: Bool?
    let is_fip: Bool?
    let fcp_enabled: Bool?
}

struct GFNFinalDisbursalModel: Codable {
    let final_disbursal_amount_l: String?
    
    //First Card
    
    let emi_card_description: String?
    
    let loan_amount_l: String?
    let requested_amount: Double?
    
    let fee_and_charges_l: String?
    let fee_and_charges: Double?
    
    let trans_fee_plus_gst_l: String?
    let trans_fee_plus_gst: Double?
    
    let processing_fee_plus_gst_l: String?
    let processing_fee_plus_gst: Double?
    
    let upfront_interest_l: String?
    let upfront_interest: Double?
    
    let add_on_l: String?
    
    let credit_report_fees_l: String?
    let credit_report_fees: Double?
    
    let insurance_l: String?
    let max_amount: Double?
    
    let disbursal_amount_l: String?
    
    let first_emi_date_l: String?
    let first_emi_date: String?
    
    let number_of_emi_l: String?
    let tenure: Int?
    
    let emi_amount_l: String?
    let emi_amount: Double?
    
    // Second Card
    
    let bill_card_description: String?
    
    let disbursed_amount_l: String?
    let final_disbursal_amount: Double?
    
    let total_payable_amount_l: String?
    
    let transaction_fee_bill_amount: Double?
    
    let bill_amount: MetadataType?
    let bill_date: String?
    
    //bottom sheet
    
    let net_amount_payable: Double?
    
    let first_emi_amt_l: String?
    
    let subsequent_emi_l: String?
    
    let effective_roi_l: String?
    let effective_roi: Double?
    
    let effective_annual_roi_l: String?
    let effective_annual_roi: Double?
    
    let total_interest_pay_l: String?
    let total_interest_pay: Double?
    
    
    //Loan Protection Plan
    
    let insurance_title: String?
    let insurance_desc: [InsuranceDesc]?
    
    struct InsuranceDesc: Codable {
        let title: String?
        let desc: String?
        let icon: String?
    }
    
    //T&C
    let sanction_letter: String?
    let financing_documents: String?
    
    //misc
    let early_foreclosure_fees: Double?
    let plan_id: MetadataType?
    
    //Confirm
    let txn_id: String?
}
