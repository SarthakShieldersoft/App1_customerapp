//
//  AmazonNotRegisterPopUp.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 07/10/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import UIKit

class AmazonNotRegisterPopUp: UIView {
     
    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var phoneNumberLbl: UILabel!
    @IBOutlet weak var subtitleLbl: UILabel!
    @IBOutlet weak var amazonRegisterButton: NextButtonView!
    
    func setProperties(){
        
        titleLbl.text = "Your registered mobile number"
        titleLbl.textColor = .darkGray
        titleLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        titleLbl.textAlignment = .center
        
        phoneNumberLbl.text = CommonUtils.shared().getValidatedString(string: StoredData.shared().loginDataModel?.phone)
        phoneNumberLbl.textColor = .darkGray
        phoneNumberLbl.font = CustomFont.shared().GETFONT_BOLD(22)
        
        subtitleLbl.text = "is not linked with Amazon"
        subtitleLbl.textColor = .darkGray
        subtitleLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        subtitleLbl.textAlignment = .center
        
        amazonRegisterButton.setProperties(nextBtnTitle: "Go to Amazon to register", delegate: self)
        amazonRegisterButton.updateWidthConstraint(multiplier: 0.7)
    }
    
    func setLayout(width: CGFloat, height: CGFloat) {
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)

        popupView.layer.masksToBounds = true
        popupView.layer.cornerRadius = 15
        
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
    }

    func showPopup() {
        popupView.alpha = 0
        
        self.popupView.frame.origin.y += 100
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popupView.alpha = 1.0
            self.popupView.frame.origin.y -= 100
        })
    }
    
    @IBAction func closeButtonClicked(_ sender: Any) {
        self.removeFromSuperview()
    }
}

extension AmazonNotRegisterPopUp : NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        closeButtonClicked(UIButton())

        if let url = URL(string: ServiceUrl.AMAZON_PAY_APP_URL) {
            UIApplication.shared.open(url)
        }
    }
}
