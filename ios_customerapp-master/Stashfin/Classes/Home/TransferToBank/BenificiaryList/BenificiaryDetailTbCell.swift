//
//  BenificiaryDetailTbCell.swift
//  Stashfin
//
//  Created by Kshitij Negi on 20/10/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class BenificiaryDetailTbCell: UITableViewCell {
    
    @IBOutlet weak var titlelbl : UILabel!
    @IBOutlet weak var subtitleLbl : UILabel!
    @IBOutlet weak var footerLbl : UILabel!
    @IBOutlet weak var button : UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }
    
    func configureCellFor(model : BenificiaryModel?){
        
        button.setCornerRadius(radius: 30)
        button.backgroundColor = UIColor(red: 51.0/255.0, green: 63.0/255.0, blue: 153.0/255.0, alpha: 1)
        button.setTitleColor( UIColor.white , for: .normal)
        titlelbl.font = CustomFont.shared().GETFONT_BOLD(16)
        subtitleLbl.font = CustomFont.shared().GETFONT_REGULAR(16)
        footerLbl.font = CustomFont.shared().GETFONT_REGULAR(16)
        titlelbl.textColor = UIColor.black
        subtitleLbl.textColor =  UIColor.gray
        footerLbl.textColor = UIColor.gray
        setData(dataModel: model)
    }
    
    private func setData(dataModel : BenificiaryModel?){
        titlelbl.text = dataModel?.benificiary_name
        let firstLetter  = dataModel?.benificiary_name?.firstLetter()
        button.setTitle( firstLetter , for: .normal)
        subtitleLbl.text = "Account No : \(CommonUtils.shared().getValidatedString(string: dataModel?.account_number))"
        footerLbl.text = "IFSC Code : \(CommonUtils.shared().getValidatedString(string: dataModel?.ifsc_code))"
    }
}

extension String{
func firstLetter() -> String {
    guard let firstChar = self.first else {
        return ""
    }
    return String(firstChar)
}
}
