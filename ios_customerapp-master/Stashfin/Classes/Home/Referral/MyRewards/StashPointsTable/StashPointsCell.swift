//
//  StashPointsCell.swift
//  Stashfin
//
//  Created by Mac New on 21/10/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class StashPointsCell: UITableViewCell {
    
    @IBOutlet weak var leftLabel: UILabel!
    @IBOutlet weak var rightLabel: UILabel!
    
    func setProperties(txRef: String, name: String, cashback: String, txnAmount: String, date: String, cb_point: String) {
        self.backgroundColor = .clear
        self.selectionStyle = .none
        self.accessoryType = .none
        
        rightLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(19)

        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: name, attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(19),
                                                                                  .foregroundColor: UIColor.black]))
        
        fullAttributedString.append(NSAttributedString(string: "\n\(date)", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(15),
                                                                                         .foregroundColor: UIColor.gray]))
        
        fullAttributedString.append(NSAttributedString(string: "\nTransaction ID : ", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(16),
                                                                                                   .foregroundColor: UIColor.black]))
        
        fullAttributedString.append(NSAttributedString(string: txRef, attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(16),
                                                                                   .foregroundColor: UIColor.black]))
        
        fullAttributedString.append(NSAttributedString(string: "\nTransaction Amount : ", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(16),
                                                                                                       .foregroundColor: UIColor.black]))
        
        fullAttributedString.append(NSAttributedString(string: txnAmount.formatCurrency, attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(16),
                                                                                                      .foregroundColor: UIColor.black]))
        
        if cashback.lowercased() == "not eligible" {
            fullAttributedString.append(NSAttributedString(string: "\nStashPoints : Not Eligible", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(16),
                                                                                                               .foregroundColor: Color.DARK_RED]))
            
            rightLabel.text = "-"
        }
        else {
            fullAttributedString.append(NSAttributedString(string: "\nStashPoints : \(cashback)", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(16),
                                                                                                               .foregroundColor: Color.MILD_GREEN]))
            
            if let cb = Double(cb_point) {
                rightLabel.text = String(format: "%.0f", cb)
            }
        }
            
        fullAttributedString.addLineSpacing()
        
        leftLabel.attributedText = fullAttributedString
    }
}
