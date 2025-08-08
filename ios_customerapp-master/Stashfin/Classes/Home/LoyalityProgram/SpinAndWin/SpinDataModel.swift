//
//  SpinDataModel.swift
//  Stashfin
//
//  Created by Kshitij Negi on 10/08/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation

class SpinDataModel : Codable {
    var spin_available : String?
    var spin_detail : [SpinDetailModel?]?
    var spin_numbers : [String?]?
}


class SpinDetailModel: Codable {
    var id : String?
    var spin_cost : String?
    var spin_eard : String?
}


