//
//  AdditionalDetailsModel.swift
//  Stashfin
//
//  Created by Kshitij Negi on 12/03/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation

class AdditionalDetailsModel : Codable {
    let okyc_required : Bool?
    let details_missing : Int?
    let address_verify_required : Bool?
    let pan : Bool?
    let fathers_name : Bool?
    let email : Bool?
    let gender : Bool?
    let dob : Bool?
    let city : Bool?
    let pin_code : Bool?
    let current_address : Bool?
    let permanent_address : Bool?
}
