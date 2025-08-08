//
//  PayNowBillViewCell.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 24/04/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

protocol PayNowBillViewCellDelegate {
    func onPressInfoBtnAction(tag: Int, emiAmount: Double, sender: UIButton)
    func onPressCheckBoxBtnAction(tag: Int, isSelected: Bool, amount: Double, loanID: String)
}

class PayNowBillViewCell: UIView {
    
    @IBOutlet weak var infoBtnWidthConstraint: NSLayoutConstraint!
    @IBOutlet weak var trailingLbl: UILabel!
    @IBOutlet weak var infoBtn: UIButton!
    @IBOutlet weak var separatorLbl: UILabel!
    @IBOutlet weak var checkBoxBtn: UIButton!
    @IBOutlet var containerVw: UIView!
    @IBOutlet weak var leadingLbl: UILabel!
    
    private var delegate: PayNowBillViewCellDelegate?
    
    private var amount: Double = 0
    private var loanID: String = ""
    private var emiAmount: Double = 0
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("PayNowBillViewCell", owner: self, options: nil)
        containerVw.fixInView(self)
    }
    
    func setProperties(leadingText: String, amount: Double, emiAmount: Double, isAmountBold: Bool = false, showInfoBtn: Bool = false, showCheckBox: Bool = true, isCheckBoxSelected: Bool = true, delegate: PayNowBillViewCellDelegate? = nil, tag:Int = 9999, separatorHide: Bool = false){
        self.amount = amount
        self.emiAmount = emiAmount
        
        leadingLbl.text = leadingText
        trailingLbl.text = "\(amount)".formatCurrency
        
        leadingLbl.font = CustomFont.shared().GETFONT_REGULAR(15)
        trailingLbl.textColor = isAmountBold ? .black : .darkGray
        trailingLbl.font = isAmountBold ? CustomFont.shared().GETFONT_BOLD(16) : CustomFont.shared().GETFONT_REGULAR(16)
        
        infoBtnWidthConstraint.constant = showInfoBtn ? 20 : 0
        
        checkBoxBtn.setCheckboxProperties(isSelected: isCheckBoxSelected)
        checkBoxBtn.isHidden = !showCheckBox
        
        separatorLbl.isHidden = separatorHide
        
        self.delegate = delegate
        
        infoBtn.tag = tag
        checkBoxBtn.tag = tag
    }
    
    func setHeaderProperties(leadingText: String, trailingText: String, separatorHide: Bool = false, showInfoBtn: Bool = false ){
        leadingLbl.text = leadingText
        trailingLbl.text = trailingText
        
        leadingLbl.textColor = .darkGray
        trailingLbl.textColor = .darkGray
        
        leadingLbl.font = CustomFont.shared().GETFONT_REGULAR(15)
        trailingLbl.font = CustomFont.shared().GETFONT_REGULAR(15)
        
        infoBtnWidthConstraint.constant = showInfoBtn ? 20 : 0
        separatorLbl.isHidden = separatorHide
    }
    
    func setLoanID(id: String) {
        loanID = id
    }
    
    @IBAction func infoBtnAction(_ sender: UIButton) {
        delegate?.onPressInfoBtnAction(tag: infoBtn.tag, emiAmount: emiAmount, sender: sender)
    }
    
    @IBAction func checkBoxBtnAction(_ sender: Any) {
        checkBoxBtn.isSelected = !checkBoxBtn.isSelected
        delegate?.onPressCheckBoxBtnAction(tag: checkBoxBtn.tag, isSelected: checkBoxBtn.isSelected, amount: amount, loanID: loanID)
    }
}
