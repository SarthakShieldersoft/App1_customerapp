//
//  CreditShieldViewModel.swift
//  Stashfin
//
//  Created by Kshitij Negi on 11/09/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation

class CreditShieldViewModel {
        
    let model = CreditShieldDataModel()

    func getText1() -> NSAttributedString {
        return NSMutableAttributedString().makeAttributedString(stringFirst: "Personal Accident Insurance cover\n", attributesDict1: [.font : CustomFont.shared().GETFONT_BOLD(15), .foregroundColor: Color.DARK_RED], stringSecond: "of up to double the loan amount", attributesDict2: [.font:CustomFont.shared().GETFONT_REGULAR(15), .foregroundColor:UIColor.black])
    }
    
    func getText2() -> NSAttributedString {
        return NSMutableAttributedString().makeAttributedString(stringFirst: "10 additional FREE ATM withdrawals\n", attributesDict1: [.font : CustomFont.shared().GETFONT_BOLD(15), .foregroundColor: Color.DARK_RED], stringSecond: "every month", attributesDict2: [.font:CustomFont.shared().GETFONT_REGULAR(15), .foregroundColor:UIColor.black])
    }    
}
