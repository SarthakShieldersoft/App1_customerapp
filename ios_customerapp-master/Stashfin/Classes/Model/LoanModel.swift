//
//  LoanModel.swift
//  Stashfin
//
//  Created by Mac Mini on 05/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import Foundation

class LoanModel {

    struct LOCModel: Codable {
        let loc_limit : Double!
        let used_loc : Double!
        let bill_date : String!
        let bill_amount : Double!
        let remaining_loc : Double!
        let can_reload_card : Bool?
        let card_found : Bool?
        let balance_on_card : Double!
        let total_balance : Double!
        let next_emi_found : Bool?
        let next_emi_date : String!
        let next_emi_amount : MetadataType!
        let total_overdue_amount : Double!
        let last_loc_found : Bool?
        let last_loc_request_date : String?
        let last_loc_request_amount : Double!
        let last_loc_request_status : String?
        let enach : String?
        let free_loc_eligible_bank_flag : String?
        let reload_card_blocked_msg : String?
        let loc_error : String?
        let foreclose_amount : Double?
        let sup_cards : Bool?
        let cashback_amount : MetadataType?
        let card_address : String?
        let waiver_campaign_url : String?
        let amazon_loc : Bool?
        let cli_eligible : Int?
        let bill_emi_amount : MetadataType?
        let bill_emi_day : MetadataType?
        let amazon_cashback: Double?
    }
    
    struct CardModel: Codable {
        let signature_upload : Bool?
        let payment_status : String?
        let card_details : CardDetails?
        var cards : Cards?
        let shipping_details: ShippingDetails?
        var balance_details : BalanceDetails?
        let card_status : CardStatus?
        let card_address_url : String?
        let new_vendor : newVendor?
        var card_not_received : String?
        let total_spent : Double?
        let total_card_cashback : Double?

        struct newVendor: Codable {
            let details: VendorDetails?
            let cards: [NewVendorCard]?
            let shipping_details: ShippingDetails?
        }
            
        struct VendorDetails: Codable {
            let entityId: String?
            let vendor_code: String?
            let vendor: String?
            let card_bank: String?
            let kycStatus: String?
        }
        
        struct NewVendorCard: Codable {
            let card_no: String?
            let registered: MetadataType?
            let otp_verified: MetadataType?
            let card_type: String?
            let kitNo: String?
        }
        
        struct ShippingDetails: Codable {
            let enable: Bool?
            let courier_status_id: MetadataType?
            let courier_status: String?
            let address_type: String?
            let courier_company: String?
            let courier_tracking_number: String?
            let dispatched_date: String?
            let courier_delivery_date: String?
            let delivery_address: String?
            let track_url : String?
        }
        
        struct CardDetails: Codable {
            let card_no : String?
            let cvv : String?
            let iin_number : String?
            let expiry_month : String?
            let expiry_year : String?
            let name : String?
            let locked_status : String?
            let need_otp_verification : Bool?
            let card_registered : Bool?
            let card_vendor : String?
            let vendor_code : String?
            let entityId : String?
            let ecom_allowed : String?
            let pos_allowed : String?
            let contactless_allowed : String?
            let atm_allowed : String?
            let card_category : String?
            let self_funding_limit : Double?
        }
        
        struct Cards: Codable {
            var virtual : PhysicalVirtualModel?
            var physical : PhysicalVirtualModel?
            
            struct PhysicalVirtualModel: Codable {
                let id : String?
                let kitNo : String?
                let card_no : String?
                let cvv : String?
                let expiry_month : String?
                let expiry_year : String?
                var lockStatus : String?
                let card_type : String?
                let registered : Bool?
                let vendor_id : String?
                let otp_verified : Bool?
                let can_customer_unlock : String?
                let card_id : String?
                let vendor : String?
                let card_bank : String?
                let card_network : String?
                let vendor_code : String?
            }
        }
        
        struct BalanceDetails: Codable {
            let limit : String?
            let used : Double?
            let available : Double?
            let disbured_amount : MetadataType?
            let next_emi_date : String?
            let pending_fund : Double?
            let loc_limit_used : String?
            let last_approved_amount : String?
        }
        
        struct CardStatus: Codable {
            let card_found : Bool?
            let card_registered : Bool?
            let otp_verified : Bool?
            let card_vendor : String?
            let cards : Cards?
        }
        
        let use_proxy_no : Bool?
        let reupload_document : Bool?
        let reupload_bank_statement : Bool?
    }
}

enum CardType: String {
    case Physical       = "P"
    case Virtual        = "V"
    case Dummy          = "D"
    case Supplementary  = "SU"
    case Army           =  "Army"
}
