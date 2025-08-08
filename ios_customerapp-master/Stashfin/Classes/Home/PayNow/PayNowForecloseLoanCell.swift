//
//  PayNowForecloseLoanCell.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 01/05/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

protocol PayNowForecloseLoanCellDelegate {
    func checkBoxAction(isSelected: Bool, amount: Double, loanID: String)
}
class PayNowForecloseLoanCell: UIView {
    @IBOutlet weak var loanIDLbl: UILabel!
    @IBOutlet weak var amountLbl: UILabel!
    @IBOutlet weak var loanView: UIView!
    @IBOutlet weak var checkBoxBtn: UIButton!
    @IBOutlet weak var loanIDValueLbl: UILabel!
    @IBOutlet weak var amountValueLbl: UILabel!
    
    private var delegate: PayNowForecloseLoanCellDelegate?
    private var amount: Double!
    private var loanID: String!
    
    @IBOutlet var containerVw: UIView!
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("PayNowForecloseLoanCell", owner: self, options: nil)
        containerVw.fixInView(self)
    }
    
    func setProperties(loanID: String, amount: Double, delegate: PayNowForecloseLoanCellDelegate? = nil){
        self.delegate = delegate
        self.amount = amount
        self.loanID = loanID
        
        loanIDLbl.text = "Loan ID"
        loanIDLbl.textColor = .darkGray
        loanIDLbl.font = CustomFont.shared().GETFONT_REGULAR(15)
        
        amountLbl.text = "Amount"
        amountLbl.textColor = .darkGray
        amountLbl.font = CustomFont.shared().GETFONT_REGULAR(15)

        loanIDValueLbl.text = loanID
        loanIDValueLbl.font = CustomFont.shared().GETFONT_REGULAR(15)
        
        amountValueLbl.text = "\(amount)".formatCurrency
        amountValueLbl.font = CustomFont.shared().GETFONT_REGULAR(15)
        
        loanView.layer.borderColor = Color.PAY_NOW_BORDER.cgColor
        loanView.layer.borderWidth = 2
        loanView.setCornerRadius(radius: 10)
        loanView.setShadow(radius: 2)

        checkBoxBtn.setCheckboxProperties()
        checkBoxBtn.isSelected = true
    }

    @IBAction func checkBoxBtnAction(_ sender: Any) {
        checkBoxBtn.isSelected = !checkBoxBtn.isSelected
        delegate?.checkBoxAction(isSelected: checkBoxBtn.isSelected, amount: amount, loanID: loanID)
    }
}
