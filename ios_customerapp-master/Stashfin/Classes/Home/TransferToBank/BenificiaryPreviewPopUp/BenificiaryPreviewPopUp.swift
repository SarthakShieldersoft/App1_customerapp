//
//  BenificiaryPreviewPopUp.swift
//  Stashfin
//
//  Created by Kshitij Negi on 21/10/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

protocol BenificiaryPreviewPopUpDelegate {
    func didTapOnCloseButton(tag :Int)
    func didTapOnDoneButton(tag:Int)
}

class BenificiaryPreviewPopUp: UIView {

    @IBOutlet weak var popUpView : UIView!
    @IBOutlet weak var nameView : CustomTextFieldView!
    @IBOutlet weak var amountView : CustomTextFieldView!
    @IBOutlet weak var rewardsView : CustomTextFieldView!
    @IBOutlet weak var dateView : CustomTextFieldView!
    @IBOutlet weak var nextButtonView : NextButtonView!
    
    var delegate : BenificiaryPreviewPopUpDelegate?

    override func layoutSubviews() {
        super.layoutSubviews()
        popUpView.round(corners: [.topLeft,.topRight], cornerRadius: 30)
    }
    
    func doInitialConfigurations(width: CGFloat, height: CGFloat , delegate : BenificiaryPreviewPopUpDelegate?) {
        self.delegate =  delegate
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        nameView.setProperties(enabled: false, setTextFieldViewProperties: false)
        amountView.setProperties(enabled: false, setTextFieldViewProperties: false)
        rewardsView.setProperties(enabled: false, setTextFieldViewProperties: false)
        dateView.setProperties(enabled: false, setTextFieldViewProperties: false)
        nameView.setFieldTitle(title: "Transfer to")
        amountView.setFieldTitle(title: "Amount")
        rewardsView.setFieldTitle(title: "Remarks")
        dateView.setFieldTitle(title: "Date")
        nextButtonView.setProperties(nextBtnTitle: "Confirm", delegate: self, isEnabled: true)
        nameView.setTextFieldFontColor(color: UIColor.black)
        amountView.setTextFieldFontColor(color: UIColor.black)
        rewardsView.setTextFieldFontColor(color: UIColor.black)
        dateView.setTextFieldFontColor(color: UIColor.black)
    }
    
    func setData(name : String? , amount : String? , remarks : String? , date : String?){
        amountView.setFieldValue(text: amount?.formatCurrency)
        rewardsView.setFieldValue(text: remarks)
        dateView.setFieldValue(text: date)
        nameView.setFieldValue(text: name)
    }
    
    func showPopup() {
        self.alpha = 1
        popUpView.alpha = 0
        self.popUpView.frame.origin.y += 100
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popUpView.alpha = 1.0
            self.popUpView.frame.origin.y -= 100
        })
    }
    
    @IBAction private func BgButtonAction(sender : UIButton){
        delegate?.didTapOnCloseButton(tag: sender.tag)
    }
    
    @IBAction private func crossButtonAction(sender : UIButton){
        delegate?.didTapOnCloseButton(tag: sender.tag)
    }

}
extension BenificiaryPreviewPopUp : NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        delegate?.didTapOnDoneButton(tag: tag)
    }
}
