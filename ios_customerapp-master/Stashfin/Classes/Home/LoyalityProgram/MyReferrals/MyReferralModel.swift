//
//  MyReferralModel.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 29/06/22.
//  Copyright © 2022 Mac. All rights reserved.
//
import Foundation
import UIKit

class BodyCell{
    let components : String
    let componentWiseStashCash : Int
    let status : Int
    
    init( components: String, componentWiseStashCash: Int, status: Int){
        self.components = components
        self.componentWiseStashCash = componentWiseStashCash
        self.status = status
    }
}


class HeaderCell {
    let name : String
    let stashCoin : Int
    let bodycells: [BodyCell]
    var isOpened : Bool = false
    
    init(name : String,stashCoin : Int, bodycells: [BodyCell],isOpened: Bool = false ){
        self.name = name
        self.stashCoin = stashCoin
        self.bodycells = bodycells
        self.isOpened = isOpened
    }
}


