//
//  LoginModelClasses.swift
//  Stashfin
//
//  Created by Mac on 18/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import Foundation

class LoginModelClasses {
    
    struct UserModel: Codable {
        let customer_id : String?
        let loan_id : String?
        let otp : String?
        let otp_time : String?
        let customer_name : String?
        let email : String?
        let phone : String?
        let dob : String?
        var profile_pic : String?
        let loan_status : String?
        let product_code : String?
        let aadhar_number : String?
        let pan_number : String?
        let house_flat_no : String?
        let address_line_1 : String?
        let address_line_2 : String?
        let address : String?
        let city_name : MetadataType?
        let state_name : String?
        let pin : String?
        let virtual_account_number : String?
        var m_pin : MetadataType?
        let auth_token : String?
        let cb_intro : MetadataType?
        let latest_loan_details : Latest_loan_details?
        let card_status : CardStatus?
        let signature_upload : Bool?
        let is_card_enabled : Bool?
        let lastDeviceLogDates : LastDeviceLogDates?
        let free_loc_eligible : Bool? //true means Billing/FCP cutomer
        let app_version : MetadataType?
        let update_required : MetadataType?
        let sup_enable : Bool?
        let paybackStatus : Bool?
        let refer_eligible : Bool?
        let card_bank_transfer : Bool?
        let occupation : MetadataType?
        let biometric : String?
        let kyc : Kyc?
        let message : String?
        let reupload_document : Bool?
        let reupload_bank_statement : Bool?
        var update_bank_details : Bool?
        var bank_update_status : String?
        let card_verification : Bool?
        let is_elevate : Bool?
        let lang : MetadataType?
        var offer_eligible : Bool?
        let tnc_acceptance : Bool?
        let is_user_rating : String?
        let login_status : Int?
        let is_repeat_customer : Int?
        let is_add_bank_account : Bool?
        var mute_notification : Bool?
        let snooze_my_emi : MetadataType?
        let all_loan_paid : Bool?
        let reject_eligible : Bool?
        let goToDashboardButton : Bool?
        let rating_type : String?
        let is_payment_overdue : Bool?
        var landing_page : String?
        let redirect_url : String?
        let skip : Int?
        let stasheasy_site : String?
        let enach_url : String?
        let account_no : String?
        let ifsc_code : String?
        let bank_name : String?
        let enach_skip : Int?
        let gender : String?
        let emp_type : String?
        let mode_of_income : String?
        let salary : String?
        let pincode : String?
        let landmark : String?
        let approved_amount : String?
        let approved_tenure : String?
        let emi_amount : MetadataType?
        let card_use_status : String?
        let agreement_links : AgreementLinks?
        let okyc_skip : Bool?
        let start : Bool?
        let approved : Bool?
        let doc_pickup : Bool?
        let disbursed : Bool?
        let telegram_registered : Bool?
        let telegram_cashback : Int?
        let videos_link : [VideosLink]?
        let is_army : Bool?
        let is_self : MetadataType?
        let pp_url : String?
        let imps_enable : Bool?
        let max_loc_limit : Double?
        let request_callback: Bool?
        let mobile_match: Bool?
        let new_user: Bool?
        let token_recived: Bool?
        let click_to_call: Int?
        let ym_chat: Int?
        let stashfin_employee: String?
        let pcr_active_subscriber: Bool?
        let maintenance_time: String?

        struct VideosLink: Codable {
            let page : String?
            let link : String?
        }
        
        struct AgreementLinks: Codable {
            let required : Bool?
            let error_msg : String?
            let applicant_pdf_url : String?
            let co_applicant_pdf_url : String?
            let colender_agreement : String?
            let colender : String?
        }
        
        struct Latest_loan_details: Codable {
            let loan_id : String?
            let requested_amount : String?
            let requested_tenure : String?
            let requested_rate : String?
            let loan_creation_date : String?
            let current_status : String?
            let product_code : String?
        }
        
        struct Kyc: Codable {
            let upload_btn : Bool?
            let popup : Bool?
            let docs : String?
            let status : String?
            let loc : Bool?
        }
        
        struct LastDeviceLogDates: Codable {
            let lastSmsDate : String?
            let lastContactDate : String?
            let lastAppDate : String?
            let lastCallDate : String?
            let lastCalenderDate : String?
        }
        
        struct CardStatus: Codable {
            let card_found : Bool?
            let card_registered : Bool?
            let otp_verified : Bool?
            let card_vendor : MetadataType?
        }
    }
}

//Use this logic when the value sometimes received is bool or int or string
//Append handlling as per requirement

enum MetadataType: Codable {
    case int(Int)
    case string(String)
    case bool(Bool)
    case double(Double)

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        
        do {
            self = try .double(container.decode(Double.self))
        }
        catch DecodingError.typeMismatch {
            do {
                self = try .int(container.decode(Int.self))
            }
            catch DecodingError.typeMismatch {
                do {
                    self = try .string(container.decode(String.self))
                }
                catch DecodingError.typeMismatch {
                    do {
                        self = try .bool(container.decode(Bool.self))
                    }
                    catch DecodingError.typeMismatch {
                        throw DecodingError.typeMismatch(MetadataType.self, DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "Encoded payload not of an expected type"))
                    }
                }
            }
        }
    }
    
    func get() -> String {
        switch self {
        case .double(let num):
            return "\(Int(num))"
        case .int(let num):
            return "\(num)"
        case .string(let num):
            return num
        case .bool(let num):
            return num.description
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .double(let double):
            try container.encode(double)
        case .int(let int):
            try container.encode(int)
        case .string(let string):
            try container.encode(string)
        case .bool(let bool):
            try container.encode(bool)
        }
    }
}
