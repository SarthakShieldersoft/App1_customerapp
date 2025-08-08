//
//  FCRIntroModel.swift
//  Stashfin
//
//  Created by Kshitij Negi on 05/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation

struct FCRIntroModel {
    let headerTitle : String
    let fcrDetail : [FCRDetailModel]
}

struct FCRDetailModel {
    let title : String
    let subtitle : String
}
