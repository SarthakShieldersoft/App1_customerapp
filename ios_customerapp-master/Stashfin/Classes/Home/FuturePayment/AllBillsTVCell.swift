//
//  AllBillsTVCell.swift
//  Stashfin
//
//  Created by Mac on 11/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class AllBillsTVCell: UITableViewCell {
    
    @IBOutlet weak var billDateLabel: UILabel!
    @IBOutlet weak var billAmountLabel: UILabel!
    @IBOutlet weak var arrowImageHeight: NSLayoutConstraint!
    @IBOutlet weak var bgView: UIView!
    
    enum CellType: String {
        case bill = "BILL"
        case emi = "EMI"
    }
    
    func setProperties(date: String, amount: String, status: String, cellType: CellType = .bill, showNext: Bool = false) {
                
        if cellType == .emi {
            if status == "0" {
                bgView.backgroundColor = .lightGray
            }
            else {
                if let emiDate = CustomDateFormatter.shared().getRespectiveDateFromString(inputString: date), Date().getDaysDifference(toDate: emiDate) > 0 {
                   bgView.backgroundColor = .white
                }
                else {
                    bgView.backgroundColor = Color.DARK_RED
                }
            }
        }
        else {
            bgView.backgroundColor = (status == "0") ? .lightGray : .white
        }
        
        bgView.setCornerRadius()
        
        let boldFont = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        let font =  CustomFont.shared().GETFONT_REGULAR(16)
        
        let attributedString = NSMutableAttributedString()
        let title = (cellType == .bill) ? CellType.bill.rawValue : CellType.emi.rawValue
        
        attributedString.append(NSAttributedString(string: "\(title) DATE",
            attributes: [.font: boldFont]))
        
        attributedString.append(NSAttributedString(string: "\n\(CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: date))",
            attributes:[
                .font: font]))
        
        billDateLabel.attributedText = attributedString
        
        let amountAttributedString = NSMutableAttributedString()
        
        amountAttributedString.append(NSAttributedString(string: "\(title) AMOUNT",
            attributes: [ .font: boldFont]))
        
        amountAttributedString.append(NSAttributedString(string: "\n\(amount.formatCurrency)",
            attributes:[
                .font: font]))
        
        billAmountLabel.attributedText = amountAttributedString
        
        arrowImageHeight.constant = showNext ? 12 : 0
    }
}
