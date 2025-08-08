//
//  MissingDetailsDataModel.swift
//  Stashfin
//
//  Created by Mac on 05/12/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation

struct MissingDetailsDataModel : Codable{
    let pan : String?
    let fathers_name : String?
    let email_id : String?
    let gender : String?
    let dob : String?
    let city : String?
    let pin_code : String?
    let current_address : Bool?
    let permanent_address : Bool?
    let salary_date : MetadataType?
    let aadhar_number : String?
    let marital_status : String?
    let resident_type : String?
    let salary : String?
    let occupation : String?
    let company_name : String?
}
