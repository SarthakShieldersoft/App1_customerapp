//
//  AddressAutoFillDataModel.swift
//  Stashfin
//
//  Created by Kshitij Negi on 11/02/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation


class AddressAutoFillDataModel  : Codable{
    var current_address : Address?
    var permanent_address : Address?
    var dob_mismatch : String?
}

class Address : Codable {
    var address : String?
    var address1 : String?
    var address2 : String?
    var city : String?
    var state : String?
    var pin_code : String?
}
