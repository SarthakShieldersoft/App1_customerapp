//
//  CBModelClasses.swift
//  Stashfin
//
//  Created by MacBook on 16/12/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import UIKit

class CBModelClasses {
    
    struct CBPlansModel: Codable{
        let plan_details: PlanDetails?
        let landing_page: String?
        let agreement_links: DCBFormPojo?

        struct DCBFormPojo: Codable{
            let colender_agreement: String?
            let credit_line_detail_sheet: String?
            let payment_undertaking: String?
            let tc_online_disbursal: String?
            let schedule_for_charges: String?
            let acknowledge_by_borrower: String?
            let venacular_declaration: String?
        }
        
        struct PlanDetails: Codable{
            let approved_amount: Double?
            let instant_amount: Double?
            let balance_amount: Double?
            let cb_repeat_loan: Bool?
            let emi_amount: Double?
            let emi_date: String?
            let processing_fees: MetadataType?
            let interest: Double?
            let advance_emi: String?
            let instant_total_amount: Double?
            let instant_upfront_interest: Double?
            let balance_total_amount: Double?
            let balance_upfront_interest: String?
            let no_of_emi: Int?
        }
    }
}


