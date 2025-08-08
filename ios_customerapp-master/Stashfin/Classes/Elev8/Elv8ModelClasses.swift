//
//  Elv8ModelClasses.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 01/11/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import UIKit

class Elv8ModelClasses {
    
    struct Elv8HomeModel: Codable {
        let status: String?
        let plans_details: [PlansDetails]?
        let approvedAmountElevate: String?
        let emiTenureElevate: String?
        let approvedTenureElevate: String?
        let rePayableAmount: Double?
        let approve_above_hours: Bool?
        let emiRemainingAmount: Int?
        let overdueCharges: String?
        let credit_report_fee: String?
        let ageing: MetadataType?
        let emiDateElevate: String?
        let totalPrincipleElevate: String?
        let totalInterestElevate: String?
        let dashboard_display_page: String?
        let principleAmount: Double?
        let interestAmount: Double?
        let totalPayableAmount: Double?
        let agreement_links: AgreementLinks?
        let UnlockedElv8Loans: [UnlockedElv8Loan]?
        let CurrentLoanEmiDetails: [CurrentLoanEmiDetail]?

        struct CurrentLoanEmiDetail: Codable {
            let sub_emi_id: String?
            let principle: String?
            let amount: String?
            let interest: String?
            let emi_date: String?
            let emi_status: String?
        }
        
        struct UnlockedElv8Loan: Codable {
            let id: String?
            let name: String?
            let amount: String?
            let is_unlocked: Int?
        }
        
        struct PlansDetails: Codable {
            let level_info: LevelInfo?
            let repayment_plan_info: [RepaymentPlanInfo]?

            struct LevelInfo: Codable {
                let level_name: String?
                let offered_amount: String?
                let cashback_offer_amount: String?
                let id: String?
                let virtual_card_disbursal: Int?
            }
            
            struct RepaymentPlanInfo: Codable {
                let id: String?
                let name: String?
                let emi_tenure: String?
                let total_tenure: String?
                let emi_principal: String?
                let emi_interest: String?
                let emi_amount: String?
                let total_amount: String?
                let total_payable_amt: String?
                let roi: String?
                let total_interest: Double?
                let platform_fee: String?
                let max_amount: String?
                let credit_report_fees: MetadataType?
                let plan_id: MetadataType?
            }
        }
        
        struct AgreementLinks: Codable {
            let sanction_letter_new: String?
            let financing_documents: String?
            let Declaration: String?
            let credit_line_detail_sheet: String?
            let payment_undertaking: String?
            let tc_online_disbursal: String?
            let schedule_for_charges: String?
            let acknowledge_by_borrower: String?
            let venacular_declaration: String?
        }
        
        //Loan Protection Plan
        
        let insurance_title: String?
        let insurance_desc: [GFNFinalDisbursalModel.InsuranceDesc]?
    }
    
    struct EMIModel {
        let number: String
        let date: String
        let amount: String
    }
    
    struct SliderModel: Codable {
        let minValue: Int
        let maxValue: Int
        let steps: Int
    }
}


