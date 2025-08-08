//
//  EnterEmailPopUpVC.swift
//  Stashfin
//
//  Created by Kshitij Negi on 09/09/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

protocol EnterEmailPopUpDelegate  {
    func didTapOnApplyButton(emailId: String, tag: Int)
    func didTapOnCloseButton()
}

class EnterEmailPopUp: UIView {
    
    @IBOutlet weak var popUpView : UIView!
    @IBOutlet weak var containerView : UIView!
    @IBOutlet weak var emailIdView : CustomTextFieldView!
    @IBOutlet weak var nextButtonView : NextButtonView!
    
    var delegate : EnterEmailPopUpDelegate?

    override func layoutSubviews() {
        super.layoutSubviews()
        popUpView.round(corners: [.topLeft,.topRight], cornerRadius: 30)
    }
    
    func doInitialConfigurations(width: CGFloat, height: CGFloat, delegate: EnterEmailPopUpDelegate?, buttonTitle: String, tag: Int = 1000) {
        self.delegate =  delegate
        self.tag = tag
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        emailIdView.setProperties(title: "Enter Your Email ID", type: .Email)
        emailIdView.setFieldValue(text: StoredData.shared().loginDataModel?.email)
        nextButtonView.setProperties(nextBtnTitle: buttonTitle, delegate: self, isEnabled: true)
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
        delegate?.didTapOnCloseButton()
    }
    
    @IBAction private func crossButtonAction(sender : UIButton){
        delegate?.didTapOnCloseButton()
    }
}

extension EnterEmailPopUp : NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        if !emailIdView.getFieldValue().isValidEmail {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_EMAILID)
        }
        else {
            delegate?.didTapOnApplyButton(emailId: emailIdView.getFieldValue(), tag: self.tag)
        }
    }
}
