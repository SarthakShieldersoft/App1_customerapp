//
//  PayNowTextFieldCell.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 17/04/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

protocol PayNowTextFieldCellDelegate {
    func dropDownBtn(selected: Bool, button: UIButton)
    func getEditableAmount(amount: Double)
}

class PayNowTextFieldCell: UIView {
    
    @IBOutlet weak var errorView: UIView!
    @IBOutlet weak var errorLbl: UILabel!
    @IBOutlet var containerVw: UIView!
    @IBOutlet weak var lovTFView: LOVTextFieldView!
    @IBOutlet weak var leadingLbl: UILabel!
    
    private var data: PayNowModelClass?
    private var paymentType: PaymentType!
    private var delegate: PayNowTextFieldCellDelegate?
    
    private var editableOverdueAmt: Int = 0
    private var editableEMIAmt: Int = 0
    
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("PayNowTextFieldCell", owner: self, options: nil)
        containerVw.fixInView(self)
    }
    
    func setProperties(leadingText: String,delegate: PayNowTextFieldCellDelegate? = nil, paymentType: PaymentType, data: PayNowModelClass? = nil) {
        self.delegate = delegate
        self.data = data
        self.paymentType = paymentType
        
        leadingLbl.text = leadingText
        if paymentType == PaymentType.EMIAmount {
            leadingLbl.textColor = .gray
        }
        leadingLbl.font = CustomFont.shared().GETFONT_REGULAR(15)
        
        errorLbl.textColor = Color.DARK_RED
        errorLbl.font = CustomFont.shared().GETFONT_REGULAR(13)
        
        lovTFView.setProperties(paymentType: paymentType, delegate: self)
    }
    
    func setTitleDropDown(amount: Double, paymentType: PaymentType){
        if paymentType == PaymentType.TotalOverDue {
            editableOverdueAmt = Int(amount.rounded())
        }
        else if paymentType == PaymentType.EMIAndOverdue {
            editableEMIAmt = Int(amount.rounded())
        }
        lovTFView.setAmountText(text: paymentType == PaymentType.EMIAmount ? "\(amount)".formatCurrency : "\(Int(amount.rounded()))")
    }
    
    func getAmount() -> Double {
        return lovTFView.getAmount()
    }
    
    private func displayError(text: String){
        errorLbl.text = text
        errorView.isHidden = text.isEmpty
    }
    
    func validateAmountAndHandleError(enteredAmount: Double, totalPayable: Double, isWaiverEnabled: Bool) {
        var errorText = ""
        
        if totalPayable < 10 {
            errorText.append("Total Payable Amount should be minimum \("\(10)".formatCurrency)\n")
        }
        
        if paymentType == PaymentType.EMIAndOverdue {
            if let error = handleError(enteredAmount: enteredAmount, totalAmount: Double(editableEMIAmt)) {
                errorText.append(error)
            }
        }
        else if paymentType == PaymentType.TotalOverDue {
            if let error = handleError(enteredAmount: enteredAmount, totalAmount: Double(editableOverdueAmt)) {
                errorText.append(error)
                if isWaiverEnabled && enteredAmount < Double(editableOverdueAmt) {
                    errorText.append("\nWaiver offer is not applicable on partial payment.")
                }
            }
        }
        
        displayError(text: errorText)
    }
    
    private func handleError(enteredAmount: Double, totalAmount: Double) -> String? {
        
        if enteredAmount > totalAmount * 3 {
            return "This payment will not be mark as the foreclosure payment, Would you like to continue?"
        }
        else if enteredAmount < totalAmount {
            return "Partial payment is subjected to additional charges."
        }
        else {
            return nil
        }
    }
}

extension PayNowTextFieldCell: LOVTextFieldViewDelegate {
    func dropDownAction(selected: Bool, button: UIButton) {
        delegate?.dropDownBtn(selected: selected, button: button)
    }
    
    func textFieldEditing(text: String, tag: Int) {
        delegate?.getEditableAmount(amount: Double(text) ?? 0)
    }
}
