//
//  FCRSelectionModel.swift
//  Stashfin
//
//  Created by Kshitij Negi on 05/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation

class FCRSelectionModel {
    let id : Int?
    let title : String
    let subtitle : String
    var isSelected = false
    let imgName : String
    
    init(title : String , subTitle : String , imgView : String , id : Int) {
        self.id = id
        self.title = title
        self.subtitle = subTitle
        self.imgName = imgView
    }
}
