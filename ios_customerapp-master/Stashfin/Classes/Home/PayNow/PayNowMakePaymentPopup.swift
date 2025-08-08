//
//  PayNowMakePaymentPopup.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 28/04/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

protocol PayNowMakePaymentPopupDelegate {
    func payNowBtnAction(isNeftSelected: Bool)
}

class PayNowMakePaymentPopup: UIView {
    
    @IBOutlet weak var payOnlineCheckBoxView: UIView!
    @IBOutlet weak var neftCheckBoxView: UIView!
    @IBOutlet weak var payOnlineLbl: UILabel!
    @IBOutlet weak var payOnlineBtn: UIButton!
    @IBOutlet weak var neftLbl: UILabel!
    @IBOutlet weak var neftBtn: UIButton!
    @IBOutlet weak var topLbl: UILabel!
    @IBOutlet weak var mainStackView: UIStackView!
    @IBOutlet weak var makePaymentBtnView: NextButtonView!
    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var errorLbl: UILabel!
    
    @IBOutlet weak var payNowDisclaimerLbl: UILabel!
    private var delegate: PayNowMakePaymentPopupDelegate?
    
    func setLayout(width: CGFloat, height: CGFloat) {
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        
        popupView.layer.masksToBounds = true
        popupView.layer.cornerRadius = 15
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
    }
    
    func setProperties(headingText: String,list: [PayMentKeyValueModel] = [], totalPayable: Double, delegate: PayNowMakePaymentPopupDelegate? = nil) {
        self.delegate = delegate
        
        let showCheckBox = totalPayable > 100000 ? true : false
        
        topLbl.text = headingText
        topLbl.font = CustomFont.shared().GETFONT_REGULAR(18)
        
        payNowDisclaimerLbl.font = CustomFont.shared().GETFONT_REGULAR(14)
        
        setRadioButtonProperties(button: neftBtn)
        setRadioButtonProperties(button: payOnlineBtn)
        
        neftLbl.text = "Pay via NEFT"
        neftLbl.font = CustomFont.shared().GETFONT_REGULAR(13)
        
        payOnlineLbl.text = "Pay Online"
        payOnlineLbl.font = CustomFont.shared().GETFONT_REGULAR(13)
        
        payOnlineCheckBoxView.isHidden = !showCheckBox
        neftCheckBoxView.isHidden = !showCheckBox
        
        neftBtn.isSelected = showCheckBox ? true : false
        
        makePaymentBtnView.setProperties(nextBtnTitle: "Make Payment", delegate: self)
        
        for (index, row) in list.enumerated() {
            let obj = PayNowAmountCell()
            obj.setProperties(leadingtext: row.key ?? "", trailingText: row.value ?? "", showSeparator: (index == list.count - 1) ? true : row.showSeparator ?? false)
            mainStackView.addArrangedSubview(obj)
        }
        
        let totalPayObj = PayNowAmountCell()
        totalPayObj.setProperties(leadingtext: "Total Payable Amount", trailingText: "\(totalPayable)".formatCurrency, showSeparator: false)
        mainStackView.addArrangedSubview(totalPayObj)
        
        if totalPayable <= 10 {
            setErrorLbl()
        }
    }
    
    func showPopup() {
        
        popupView.alpha = 0
        
        self.popupView.frame.origin.y += 100
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popupView.alpha = 1.0
            self.popupView.frame.origin.y -= 100
        })
    }
    
    private func setRadioButtonProperties(button: UIButton){
        button.setImage(UIImage(named: "radio_btn"), for: .normal)
        button.setImage(UIImage(named: "radio_btn_selected"), for: .selected)
    }
    
    private func showPayNowDisclamer(show: Bool){
        payNowDisclaimerLbl.text = show ? "*Make sure your online limit is sufficient for the required payment" : ""
    }
    
    private func setErrorLbl() {
        errorLbl.text = "Amount should be greater than \("10".formatCurrency)"
        errorLbl.font = CustomFont.shared().GETFONT_REGULAR(13)
        errorLbl.textColor = Color.DARK_RED
        makePaymentBtnView.enableButton(isEnabled: false)
    }
    
    @IBAction func crossBtnAction(_ sender: Any) {
        self.removeFromSuperview()
    }
    
    @IBAction func bgBtnAction(_ sender: Any) {
        self.removeFromSuperview()
    }
    
    @IBAction func neftBtnAction(_ sender: Any) {
        neftBtn.isSelected = !neftBtn.isSelected
        payOnlineBtn.isSelected = !payOnlineBtn.isSelected
        
        showPayNowDisclamer(show: payOnlineBtn.isSelected)
    }
    
    @IBAction func payOnlineBtnAction(_ sender: Any) {
        neftBtn.isSelected = !neftBtn.isSelected
        payOnlineBtn.isSelected = !payOnlineBtn.isSelected
        
        showPayNowDisclamer(show: payOnlineBtn.isSelected)
    }
}


extension PayNowMakePaymentPopup: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        delegate?.payNowBtnAction(isNeftSelected: neftBtn.isSelected)
    }
}
