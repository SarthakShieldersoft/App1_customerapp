//
//  CardDeliveryAddressVM.swift
//  Stashfin
//
//  Created by Kshitij Negi on 29/11/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation
import UIKit


class CardDeliveryAddressVM {
    
    let dModel = CardDeliveryAddressDataModel()
    let font  = CustomFont.shared().GETFONT_REGULAR(16)
    let boldFont = CustomFont.shared().GETFONT_BOLD(18)
    let medium = CustomFont.shared().GETFONT_SEMI_BOLD(16)
    let grayColor = UIColor.darkGray
    
    func getTextColorGray() -> UIColor {
        return  grayColor
    }

    func getNxtButtontext() -> String {
        return dModel.nxtButtonText
    }
    
    func getAddressStaticText() -> String {
        return dModel.staticAddress
    }
    
    func getButtonText() -> String {
        return dModel.buttonText
    }
    
    func getTitleText() -> String{
        return dModel.staticText
    }
    
    func getSubTitleText() -> String{
        return dModel.staticText2
    }
    
    func setAddressdata(address : String?) {
        dModel.addressStr = address
    }
    
    func getAddressData() -> String? {
        return dModel.addressStr
    }
    
    func getFontRegular() -> UIFont {
        return font
    }
    
    func getFontBold() -> UIFont {
        return boldFont
    }
    
    func getFontMedium() -> UIFont {
        return medium
    }
    
}
