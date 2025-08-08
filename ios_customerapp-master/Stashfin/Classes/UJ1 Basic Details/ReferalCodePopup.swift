//
//  ReferalCodePopup.swift
//  Stashfin
//
//  Created by Mac on 17/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

protocol ReferalCodeDelegate {
    func dismissPopup()
    func applyReferalCode(code: String)
}

class ReferalCodePopup: UIView {
    
    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var staticLabel: UILabel!
    @IBOutlet weak var referalCodeTextField: NoCopyPasteMenuTF!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet var bgButton: UIButton!
    
    private var delegate: ReferalCodeDelegate?
    
    func setProperties(width: CGFloat, height: CGFloat, delegate: ReferalCodeDelegate) {
        
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        self.delegate = delegate
        
        buttonView.setProperties(nextBtnTitle: "Apply", delegate: self)
        
        staticLabel.text = "Please enter your Stashfin referral code to get your special offer."
        staticLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        
        referalCodeTextField.font = CustomFont.shared().GETFONT_REGULAR(17)
        referalCodeTextField.setMainViewProperties()
        
        popupView.layer.cornerRadius = 15
        self.backgroundColor = UIColor.black.withAlphaComponent(0.4)
    }
    
    func showPopup() {
        if let code = CommonUtils.shared().getDataFromSecretUserDefault(key: UserDefaultKey.REFERRAL_CODE) as? String, !code.isEmpty {
            referalCodeTextField.text = code
        }
        
        self.alpha = 1
        self.popupView.alpha = 0
        self.popupView.frame.origin.y += 100
        
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popupView.alpha = 1.0
            self.popupView.frame.origin.y -= 100
        })
    }
    
    @IBAction func bgButtonClicked(_ sender: Any) {
        self.alpha = 0
        delegate?.dismissPopup()
    }
}

extension ReferalCodePopup: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        if referalCodeTextField.text?.isEmpty ?? true {
            CommonAlert.shared().showAlert(message: "Please enter valid code")
            return
        }
        
        self.alpha = 0
        delegate?.applyReferalCode(code: referalCodeTextField.text ?? "")
    }
}
