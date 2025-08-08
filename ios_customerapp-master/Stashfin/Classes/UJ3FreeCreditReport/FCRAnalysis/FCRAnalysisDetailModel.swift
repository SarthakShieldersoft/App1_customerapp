//
//  FCRAnalysisDetailModel.swift
//  Stashfin
//
//  Created by Kshitij Negi on 19/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation

struct FCRAnalysisDetailModel : Decodable{
    let id : Int?
    let name : String?
    let value : MetadataType?
    let tip_title : String?
    let tip_message : String?
    let  month : MetadataType?
    let open_account : MetadataType?
    let detail : [FCRDetailItem]?
}

struct FCRDetailItem : Decodable {
    let name : String?
    let value : MetadataType?
}


