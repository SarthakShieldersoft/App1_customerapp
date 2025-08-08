//
//  RaiseYourQueryPopupView.swift
//  Stashfin
//
//  Created by Mac on 12/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class RaiseYourQueryPopupView: UIView {
    
    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var bgButton: UIButton!
    @IBOutlet weak var imgview: UIImageView!
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var textView: UITextView!
    @IBOutlet weak var buttonView: NextButtonView!
    
    func setProperties(width: CGFloat, height: CGFloat) {
        
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        
        popupView.layer.cornerRadius = 15
        self.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        
        titleLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        
        let attributedString = NSMutableAttributedString()
        
        attributedString.append(NSAttributedString(string: "Raise your concern",
                                                          attributes: [ .font: CustomFont.shared().GETFONT_SEMI_BOLD(17)]))
        
        attributedString.append(NSAttributedString(string: "\n Our team will reach out to you shortly",
                                                          attributes:[
                                                            .font: CustomFont.shared().GETFONT_REGULAR(15)]))
        
        titleLabel.attributedText = attributedString
        
        textView.font = CustomFont.shared().GETFONT_REGULAR(17)
        textView.layer.cornerRadius = 10
        textView.layer.borderWidth = 1
        textView.layer.borderColor = Color.DARK_RED.cgColor
        textView.placeholder = "Raise your concern"
        
        buttonView.setProperties(nextBtnTitle: "Submit", delegate: self)
    }
    
    func showPopup() {
        
        self.alpha = 1
        self.popupView.alpha = 0
        self.popupView.frame.origin.y += 100
        
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popupView.alpha = 1.0
            self.popupView.frame.origin.y -= 100
        })
    }
    
    @IBAction func closeButtonAction(_ sender: Any) {
        self.alpha = 0
        textView.resignFirstResponder()
    }
    
    private func raiseTicketService() {
        
        let param: [String: String] = ["mode" : "create_snooze_ticket",
                                       "desc" : textView.text]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" {
                    CommonAlert.shared().showAlert(message: "Your concern has been raised successfully. Our team will reach out to you shortly.", okTitle: "Ok", okAction: { (action) in
                        
                        self.alpha = 0
                        
                        if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
                            menuVC.moveToHomeVC()
                        }
                    })
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
}

extension RaiseYourQueryPopupView: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        textView.resignFirstResponder()
        
        if textView.text.isEmpty || textView.text.count <= 10 {
            CommonAlert.shared().showAlert(message: "Please enter at least 10 characters in concern")
        }
        else {
            raiseTicketService()
        }
    }
}
