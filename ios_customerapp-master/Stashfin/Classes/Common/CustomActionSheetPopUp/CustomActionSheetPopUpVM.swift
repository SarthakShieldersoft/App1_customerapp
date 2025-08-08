//
//  CustomActionSheetPopUpVM.swift
//  Stashfin
//
//  Created by Kshitij Negi on 01/12/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation

class CustomActionSheetPopUpVM {
    
    let dModel = CustomPopUpModel()

    
    func getAttributedText() -> NSAttributedString {
        return getAttributedString(string1: dModel.attributedText1, string2: dModel.attributedText2)
    }
    
    
    func getButtonText() -> String{
        return dModel.buttonText
    }
    
    
    private func getAttributedString(string1 :String , string2 : String)  -> NSMutableAttributedString {
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: string1, attributes: [.font: CustomFont.shared().GETFONT_BOLD(24)]))
        
        fullAttributedString.append(NSAttributedString(string: string2, attributes:[.font: CustomFont.shared().GETFONT_REGULAR(18)]))
        return fullAttributedString
    }

}
